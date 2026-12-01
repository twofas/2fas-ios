//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2025 Two Factor Authentication Service, Inc.
//  Contributed by Zbigniew Cisiński. All rights reserved.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program. If not, see <https://www.gnu.org/licenses/>
//

import Foundation
import CloudKit
import Common

final class MigrationHandler {
    var isMigratingToV3: Callback?
    var setFirstStart: Callback?
    var finishedMigratingToV3: Callback?
    var isVaultKnown: (() -> Bool)?
    var migrationAbandoned: ((Bool) -> Void)?
    var clearCloudState: Callback?
    
    private(set) var isMigrating = false
    
    private let zoneManager: ZoneManager
    private let cloudProbe: CloudProbing
   
    init(
        zoneManager: ZoneManager,
        cloudProbe: CloudProbing
    ) {
        self.zoneManager = zoneManager
        self.cloudProbe = cloudProbe
    }
}

/// What to do with the vaults found in the cloud
enum VaultMigrationDecision: Equatable {
    /// The current vault is there (migrated by another device, or by this one earlier) – it's used as it is
    case useCurrentVault
    /// Nothing in the cloud – the current vault is started clean
    case startClean
    /// An older vault has the data: it's read from `zoneName` and then written to the current vault
    case migrate(from: String)
    
    /// - Parameter migrationInterrupted: this device started a migration and didn't finish it. The current vault
    ///   may be there with only a part of the data, written by this device – as long as the older vault is
    ///   there too (nobody retired it), the migration is done again: read from the older one, merged into
    ///   what the current one has.
    static func decide(found: [VaultVersion], migrationInterrupted: Bool = false) -> VaultMigrationDecision {
        if found.contains(.v4) {
            let older = found.filter { $0 != .v4 }
            guard migrationInterrupted, !older.isEmpty else { return .useCurrentVault }
            return decide(found: older)
        }
        if found.isEmpty { return .startClean }
        // The newest of the older vaults – the ones before it were migrated into it
        if found.contains(.v3) { return .migrate(from: Config.vaultV2) }
        return .migrate(from: Config.vaultV1)
    }
}

extension MigrationHandler: MigrationHandling {
    var isMigratingInV1Zone: Bool {
        zoneManager.currentZoneID.zoneName == Config.vaultV1 && isMigrating
    }
    
    @MainActor
    func checkIfMigrationNeeded() async -> Bool {
        if isMigrating { return true }
        // What was remembered is trusted only while something of that vault is cached. With nothing cached
        // (the backup was just turned on, the cache was reset, the vault was removed) the cloud is asked again:
        // the current vault may be gone while an older one still has the data – started clean on what was
        // remembered, that data would never be migrated.
        if ConstStorage.cloudMigratedToV4, isVaultKnown?() != false {
            Log("MigrationHandler: cached value - already migrated", module: .cloudSync)
            zoneManager.setCurrentZoneID(Config.vaultV3)
            return true
        }
        Log("MigrationHandler: probing cloud", module: .cloudSync)
        do {
            let result = try await withCheckedThrowingContinuation { continuation in
                cloudProbe.checkForVaults { result in
                    continuation.resume(with: result)
                }
            }
            Log(
                "MigrationHandler: vaults found: \(result), remembered as migrated: "
                + "\(ConstStorage.cloudMigratedToV4), something of the vault cached: "
                + "\(isVaultKnown?() != false), a migration left unfinished: "
                + "\(ConstStorage.vaultMigrationInProgress)",
                module: .cloudSync
            )
            let decision = VaultMigrationDecision.decide(
                found: result,
                migrationInterrupted: ConstStorage.vaultMigrationInProgress
            )
            switch decision {
            case .useCurrentVault:
                Log("MigrationHandler: probed value - already migrated", module: .cloudSync)
                zoneManager.setCurrentZoneID(Config.vaultV3)
                ConstStorage.cloudMigratedToV4 = true
                // The older vault is gone or retired – whoever did it has the data in the current one
                ConstStorage.vaultMigrationInProgress = false
                clearCloudState?()
            case .startClean:
                Log("MigrationHandler: probed value - clean iCloud", module: .cloudSync)
                zoneManager.setCurrentZoneID(Config.vaultV3)
                ConstStorage.cloudMigratedToV4 = true
                ConstStorage.vaultMigrationInProgress = false
                clearCloudState?()
            case .migrate(let zoneName):
                if ConstStorage.vaultMigrationInProgress {
                    Log(
                        "MigrationHandler: the migration was interrupted – doing it again from \(zoneName)",
                        module: .cloudSync
                    )
                } else {
                    Log("MigrationHandler: awaiting migration from \(zoneName)", module: .cloudSync)
                }
                zoneManager.setCurrentZoneID(zoneName)
                // Whatever was remembered: the data is in the older vault
                ConstStorage.cloudMigratedToV4 = false
                ConstStorage.vaultMigrationInProgress = true
                isMigrating = true
                setFirstStart?()
                isMigratingToV3?()
            }
            return true
        } catch {
            // Without knowing what is in the cloud nothing is decided: no vault is chosen and nothing is
            // remembered. A cloud that couldn't be read isn't an empty one – starting the current vault clean
            // now would make every other device leave the vault that has the data.
            Log("MigrationHandler - can't probe cloud, the sync doesn't go on", module: .cloudSync, severity: .error)
            return false
        }
    }
    
    func restartAfterVaultWasRetired() {
        Log(
            "MigrationHandler: the vault read for the migration was retired – checking the cloud again",
            module: .cloudSync
        )
        ConstStorage.vaultMigrationInProgress = false
        abandonMigration(dataIsInCurrentVault: true)
    }
    
    func accountChanged() {
        Log("MigrationHandler: account changed – the vaults are checked again", module: .cloudSync)
        abandonMigration(dataIsInCurrentVault: false)
        ConstStorage.cloudMigratedToV4 = false
        ConstStorage.oldVaultsRetirementPending = false
        ConstStorage.vaultMigrationInProgress = false
    }
        
    private func abandonMigration(dataIsInCurrentVault: Bool) {
        guard isMigrating else { return }
        isMigrating = false
        migrationAbandoned?(dataIsInCurrentVault)
    }
    
    func migrateIfNeeded() -> Bool {
        guard isMigrating else { return false }
        Log(
            "MigrationHandler: zone \(zoneManager.currentZoneID.zoneName) is done, sealed records: "
            + "\(zoneManager.usesSealedRecords)",
            module: .cloudSync
        )
        if !zoneManager.usesSealedRecords {
            Log("MigrationHandler: migration from an older Vault", module: .cloudSync)
            zoneManager.setCurrentZoneID(Config.vaultV3)
            return true
        } else {
            Log("MigrationHandler: migrated", module: .cloudSync)
            isMigrating = false
            ConstStorage.cloudMigratedToV4 = true
            ConstStorage.vaultMigrationInProgress = false
            // The data of the older vault is in the current one now – this device retires the older ones
            ConstStorage.oldVaultsRetirementPending = true
            Task { @MainActor in
                finishedMigratingToV3?()
                NotificationCenter.default.post(name: .vaultWasMigrated, object: nil)
            }
            return false
        }
    }
}
