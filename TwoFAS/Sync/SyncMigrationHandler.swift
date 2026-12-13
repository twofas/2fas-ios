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

import Common

public protocol SyncMigrationHandling: AnyObject {
    var showMigrationToNewestVersion: (() -> Void)? { get set }
    var migrationEndedSuccessfuly: (() -> Void)? { get set }
    
    var reencryptionEndedSuccessfuly: (() -> Void)? { get set }
    
    var showiCloudIsEncryptedByUser: (() -> Void)? { get set }
    var showiCloudIsEncryptedBySystem: (() -> Void)? { get set }
    var showNeverVersionOfiCloud: (() -> Void)? { get set }
    var showMissingSystemKey: (() -> Void)? { get set }
    var currentEncryption: CloudEncryptionType? { get }
    
    func changePassword(_ password: String)
    /// - Returns: `false` when the change can't be made – another one is in progress, or this device has no
    ///   system key the other devices could get. Nothing is changed then.
    @discardableResult
    func migrateToSystemPassword() -> Bool
    func switchLocallyToUseSystemPassword()
    func setMissingUserPassword(_ password: String)
    /// Brings back the user's key from the password on a device that lost it (or never had it).
    /// - Parameter completion: Called on the main thread; `false` when the password isn't the one the cloud is
    ///   encrypted with.
    func recoverMissingUserKey(_ password: String, completion: @escaping (Bool) -> Void)
    
    func verifyUserPassword(_ password: String, completion: @escaping (Bool) -> Void)
}

final class SyncMigrationHandler {
    private enum SyncMigrationChangeType {
        case system
        /// The key of the new password, already derived
        case userKey(Data)
    }
    
    var showMigrationToNewestVersion: (() -> Void)?
    var migrationEndedSuccessfuly: (() -> Void)?
    
    var reencryptionEndedSuccessfuly: (() -> Void)?
    
    var showiCloudIsEncryptedByUser: (() -> Void)?
    var showiCloudIsEncryptedBySystem: (() -> Void)?
    var showNeverVersionOfiCloud: (() -> Void)?
    var showMissingSystemKey: (() -> Void)?
    var synchronize: (() -> Void)?
    /// Syncs again after the backup was stopped on a key or a password: from a full fetch, with the local data
    /// logged as a first import. The stop cleared the log of changes – without it nothing local would be merged,
    /// and what only this device has would be taken for deleted.
    var restart: (() -> Void)?
    var enable: (() -> Void)?
    
    var currentEncryption: CloudEncryptionType? {
        switch syncEncryptionHandler.encryptionType {
        case .system: .system
        case .user: .user
        }
    }
    
    /// The encryption reference of the Info record, as last fetched
    var cloudEncryptionReference: (() -> Data?)?
    
    private var canChangePassword = false
    private var passwordChangePending: SyncMigrationChangeType?
    private var isMigrating = false
    /// The vault that was being migrated was retired by another device, which moved the data to the current one:
    /// the migration is reported as ended once this device is in sync with it
    private var reportsMigrationEndedAfterSync = false
    private var isReencrypting = false
    /// The key of a new password is being derived – the change of the password has started, but isn't pending yet
    private var isDerivingUserKey = false
    private var isiCloudEncryptedByDifferentUserPass = false
    private var enableIfSuccess = false
    
    private let migrationHandler: MigrationHandling
    private let reencryptionHandler: ReencryptionHandling
    private let syncEncryptionHandler: SyncEncryptionHandler

    init(
        migrationHandler: MigrationHandling,
        reencryptionHandler: ReencryptionHandling,
        syncEncryptionHandler: SyncEncryptionHandler
    ) {
        self.migrationHandler = migrationHandler
        self.reencryptionHandler = reencryptionHandler
        self.syncEncryptionHandler = syncEncryptionHandler
        
        reencryptionHandler.isReencryptionPending = { [weak self] () -> Bool in
            guard let self, let passwordChangePending else { return false }
            if case .system = passwordChangePending,
               self.syncEncryptionHandler.usesLocalSystemKey,
               !self.syncEncryptionHandler.promoteLocalSystemKey() {
                // Without a system key the other devices can get, the backup stays on the password
                Log(
                    "SyncMigrationHandler: the change to the system key was dropped – no system key to share",
                    module: .cloudSync,
                    severity: .error
                )
                self.passwordChangePending = nil
                self.isReencrypting = false
                return false
            }
            // The key that is replaced is kept until every record is sealed with the new one
            self.syncEncryptionHandler.beginKeyChange()
            switch passwordChangePending {
            case .system:
                Log("SyncMigrationHandler: applying the change of the key – to the system key", module: .cloudSync)
                self.syncEncryptionHandler.setSystemKey(promotingLocalSystemKey: true)
            case .userKey(let key):
                Log("SyncMigrationHandler: applying the change of the key – to a password", module: .cloudSync)
                self.syncEncryptionHandler.setUserKey(key)
            }
            self.passwordChangePending = nil
            return true
        }
        reencryptionHandler.didFinishReencryption = { [weak self] in
            self?.reencryptionEndedSuccessfuly?()
        }
        
        migrationHandler.isMigratingToV3 = { [weak self] in
            Log("SyncMigrationHandler: migration started", module: .cloudSync)
            self?.isMigrating = true
            self?.showMigrationToNewestVersion?()
        }
        
        migrationHandler.finishedMigratingToV3 = { [weak self] in
            Log("SyncMigrationHandler: migration finished", module: .cloudSync)
            self?.isMigrating = false
            self?.migrationEndedSuccessfuly?()
        }
        
        migrationHandler.migrationAbandoned = { [weak self] dataIsInCurrentVault in
            Log(
                "SyncMigrationHandler: migration abandoned, data in the current vault: \(dataIsInCurrentVault)",
                module: .cloudSync
            )
            self?.isMigrating = false
            // The screen of the migration is still waiting for its result
            self?.reportsMigrationEndedAfterSync = dataIsInCurrentVault
        }
    }
}

extension SyncMigrationHandler: SyncMigrationHandling {
    func changePassword(_ password: String) {
        guard passwordChangePending == nil, !isMigrating, !isReencrypting else {
            logRefused("changePassword")
            return
        }
        Log("SyncMigrationHandler: changePassword – deriving the key", module: .cloudSync)
        isReencrypting = true
        isDerivingUserKey = true
        // Derived before the change is queued, off the main thread – the sync that applies it only swaps the keys.
        // A new key never gets weaker parameters than the current ones.
        syncEncryptionHandler.deriveUserKey(for: password, parameters: .current) { [weak self] key in
            guard let self else { return }
            isDerivingUserKey = false
            // The backup stopped or was turned off while the key was derived – the change was dropped
            guard isReencrypting else {
                Log("SyncMigrationHandler: changePassword – dropped, the backup stopped meanwhile", module: .cloudSync)
                return
            }
            guard let key else {
                Log("SyncMigrationHandler: Can't create user key!", module: .cloudSync, severity: .error)
                isReencrypting = false
                return
            }
            passwordChangePending = .userKey(key)
            let started = changePasswordOrQueue()
            Log("SyncMigrationHandler: changePassword – key derived, sync started: \(started)", module: .cloudSync)
        }
    }
    
    @discardableResult
    func migrateToSystemPassword() -> Bool {
        guard passwordChangePending == nil, !isMigrating, !isReencrypting else {
            logRefused("migrateToSystemPassword")
            return false
        }
        // Checked now, while the result can still be told: the backup is about to be sealed with the system
        // key, and a stand-in that only this device has has to become that key first
        if syncEncryptionHandler.usesLocalSystemKey, !syncEncryptionHandler.promoteLocalSystemKey() {
            Log(
                "SyncMigrationHandler: migrateToSystemPassword refused – no system key to share",
                module: .cloudSync,
                severity: .error
            )
            return false
        }
        isReencrypting = true
        passwordChangePending = .system
        let started = changePasswordOrQueue()
        Log("SyncMigrationHandler: migrateToSystemPassword – sync started: \(started)", module: .cloudSync)
        return true
    }
    
    func setMissingUserPassword(_ password: String) {
        guard isiCloudEncryptedByDifferentUserPass, !isDerivingUserKey else {
            Log(
                "SyncMigrationHandler: setMissingUserPassword refused – cloud asks for a password: "
                + "\(isiCloudEncryptedByDifferentUserPass), deriving a key: \(isDerivingUserKey)",
                module: .cloudSync,
                severity: .error
            )
            return
        }
        Log("SyncMigrationHandler: setMissingUserPassword – checking the password", module: .cloudSync)
        isDerivingUserKey = true
        let finish = { [weak self] in
            guard let self else { return }
            Log("SyncMigrationHandler: setMissingUserPassword – syncing from scratch", module: .cloudSync)
            isDerivingUserKey = false
            isiCloudEncryptedByDifferentUserPass = false
            enableIfSuccess = true
            restart?()
        }
        // The key the cloud is encrypted with: derived with the salt and the parameters of the cloud. Without
        // them (an Info record from before they were stored) the key is derived the way it always was.
        // Everything is derived off the main thread.
        syncEncryptionHandler.recoverUserKey(
            password: password,
            cloudReference: cloudEncryptionReference?()
        ) { [weak self] recovered in
            guard let self, !recovered else {
                finish()
                return
            }
            guard syncEncryptionHandler.hasSystemEncryptionElements else {
                // Without a salt and a system key of its own this device has nothing else to derive the key
                // with: the password is wrong. No key is set – a user's key without the rest would be reported
                // as missing keys. The sync stops on the password again, and it's asked for once more.
                Log(
                    "SyncMigrationHandler: setMissingUserPassword – the password doesn't open the cloud and "
                    + "this device has no keys of its own, asking again",
                    module: .cloudSync
                )
                finish()
                return
            }
            // The sync decides: with a wrong password it stops on the same reason again
            Log(
                "SyncMigrationHandler: setMissingUserPassword – the password doesn't open the reference this "
                + "device has, deriving the key with the current parameters",
                module: .cloudSync
            )
            syncEncryptionHandler.deriveUserKey(for: password, parameters: .current) { [weak self] key in
                if let key {
                    self?.syncEncryptionHandler.setUserKey(key)
                } else {
                    Log("SyncMigrationHandler: Can't create user key!", module: .cloudSync, severity: .error)
                }
                finish()
            }
        }
    }
    
    func recoverMissingUserKey(_ password: String, completion: @escaping (Bool) -> Void) {
        syncEncryptionHandler.recoverUserKey(
            password: password,
            cloudReference: cloudEncryptionReference?()
        ) { [weak self] recovered in
            Log("SyncMigrationHandler: recoverMissingUserKey – recovered: \(recovered)", module: .cloudSync)
            if recovered, let self {
                isiCloudEncryptedByDifferentUserPass = false
                enableIfSuccess = true
                restart?()
            }
            completion(recovered)
        }
    }
    
    // locally user, but iCloud is using system
    func switchLocallyToUseSystemPassword() {
        guard passwordChangePending == nil, !isMigrating, !isReencrypting else {
            logRefused("switchLocallyToUseSystemPassword")
            return
        }
        Log("SyncMigrationHandler: switching this device to the system key", module: .cloudSync)
        syncEncryptionHandler.setSystemKey()
        enableIfSuccess = true
        restart?()
    }
    
    func cloudStateChange(_ state: CloudCurrentState) {
        switch state {
        case .unknown:
            canChangePassword = false
        case .disabledNotAvailable(let reason):
            // The failure is shown by whoever watches the state – nothing is left to report as a success
            reportsMigrationEndedAfterSync = false
            if enableIfSuccess {
                // The sync that was started with a password or a key ended on something else: the backup isn't
                // turned on by a later sync, and the password can be given again
                Log("SyncMigrationHandler: the sync started with a password or a key stopped", module: .cloudSync)
                enableIfSuccess = false
                isiCloudEncryptedByDifferentUserPass = true
            }
            if reason != .overQuota {
                // A change of the password that was waiting for a sync doesn't wait for a backup that stopped
                dropPendingPasswordChange()
            }
            switch reason {
            case .newerVersion:
                canChangePassword = false
                showNeverVersionOfiCloud?()
            case .cloudEncryptedUser:
                canChangePassword = false
                isiCloudEncryptedByDifferentUserPass = true
                showiCloudIsEncryptedByUser?()
            case .cloudEncryptedSystem:
                canChangePassword = true
                showiCloudIsEncryptedBySystem?()
            case .overQuota, .disabledByUser, .useriCloudProblem, .error, .incorrectService, .encryptionError,
                    .other:
                // Shown by whoever watches the state itself (`SyncMigrationInteractor`, the Backup settings)
                canChangePassword = false
            }
        case .disabledAvailable:
            reportsMigrationEndedAfterSync = false
            enableIfSuccess = false
            dropPendingPasswordChange()
            canChangePassword = false
        case .enabled(let sync):
            switch sync {
            case .syncing:
                canChangePassword = false
            case .synced:
                canChangePassword = true
                if reportsMigrationEndedAfterSync {
                    Log("SyncMigrationHandler: in sync with the vault another device migrated", module: .cloudSync)
                    reportsMigrationEndedAfterSync = false
                    migrationEndedSuccessfuly?()
                }
                if passwordChangePending == nil && !isDerivingUserKey {
                    isReencrypting = false
                }
                if !changePasswordOrQueue() {
                    if enableIfSuccess {
                        Log("SyncMigrationHandler: synced with the given key – backup on", module: .cloudSync)
                        enable?()
                        enableIfSuccess = false
                        if syncEncryptionHandler.usesLocalSystemKey {
                            Log("SyncMigrationHandler: synced without the system key", module: .cloudSync)
                            showMissingSystemKey?()
                        }
                    }
                 }
            }
        }
    }
    
    func verifyUserPassword(_ password: String, completion: @escaping (Bool) -> Void) {
        syncEncryptionHandler.verifyUserPassword(password, completion: completion)
    }
}

private extension SyncMigrationHandler {
    func dropPendingPasswordChange() {
        if passwordChangePending != nil {
            Log("SyncMigrationHandler: a change of the key that was waiting was dropped", module: .cloudSync)
        }
        passwordChangePending = nil
        isReencrypting = false
    }
    
    /// Why nothing happened: the three things that hold a change of the key back
    func logRefused(_ action: String) {
        Log(
            "SyncMigrationHandler: \(action) refused – change pending: \(passwordChangePending != nil), "
            + "migrating: \(isMigrating), reencrypting: \(isReencrypting)",
            module: .cloudSync,
            severity: .error
        )
    }
    
    @discardableResult
    func changePasswordOrQueue() -> Bool {
        guard canChangePassword, passwordChangePending != nil else {
            return false
        }
        synchronize?()
        return true
    }
}
