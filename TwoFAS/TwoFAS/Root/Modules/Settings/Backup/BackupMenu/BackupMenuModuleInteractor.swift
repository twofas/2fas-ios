//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2023 Two Factor Authentication Service, Inc.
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
import Common
import Data

protocol BackupMenuModuleInteracting: AnyObject {
    func startMonitoring()
    func stopMonitoring()
    
    func erase(completion: @escaping ResultCallback)
    
    var isBackupAllowed: Bool { get }
    var isBackupOn: Bool { get }
    var exportEnabled: Bool { get }
    var isBackupAvailable: Bool { get }
    var isCloudBackupConnected: Bool { get }
    var isCloudBackupSynced: Bool { get }
    var isCloudBackupSyncing: Bool { get }
    var reload: Callback? { get set }
    var iCloudState: CloudState { get }
    var encryptionTypeIsUser: Bool { get }
    var backupEncryption: CloudEncryptionType? { get }
    
    func toggleBackup()
    
    var syncSuccessDate: Date? { get }

    func reloadKeys()
    func disableAndForgetAll()

    var openBackupExportOnAppear: Bool { get }
    func setOpenBackupExportOnAppear(_ value: Bool)
    
    /// The error that ended the backup, kept until the next sync starts or the user dismisses it
    var syncError: CloudState.NotAvailableReason? { get }
    func clearSyncError()
}

final class BackupMenuModuleInteractor {
    private let serviceListingInteractor: ServiceListingInteracting
    private let cloudBackup: CloudBackupStateInteracting
    private let mdmInteractor: MDMInteracting
    private let appStateInteractor: AppStateInteracting
    private let syncErrorInteractor: SyncErrorInteracting

    init(
        serviceListingInteractor: ServiceListingInteracting,
        cloudBackup: CloudBackupStateInteracting,
        mdmInteractor: MDMInteracting,
        appStateInteractor: AppStateInteracting,
        syncErrorInteractor: SyncErrorInteracting
    ) {
        self.serviceListingInteractor = serviceListingInteractor
        self.cloudBackup = cloudBackup
        self.mdmInteractor = mdmInteractor
        self.appStateInteractor = appStateInteractor
        self.syncErrorInteractor = syncErrorInteractor
    }
}

extension BackupMenuModuleInteractor: BackupMenuModuleInteracting {
    var isBackupAllowed: Bool {
        !mdmInteractor.isBackupBlocked
    }
    
    var syncError: CloudState.NotAvailableReason? {
        syncErrorInteractor.syncError
    }
    
    func clearSyncError() {
        syncErrorInteractor.clearSyncError()
    }
    
    func erase(completion: @escaping ResultCallback) {
        cloudBackup.erase(completion: completion)
    }
    
    var reload: Callback? {
        get {
            cloudBackup.stateChanged
        }
        set {
            cloudBackup.stateChanged = newValue
        }
    }
    
    var iCloudState: CloudState {
        cloudBackup.iCloudState
    }
    
    var isCloudBackupSynced: Bool {
        cloudBackup.isCloudBackupSynced
    }
    
    var isCloudBackupSyncing: Bool {
        cloudBackup.isCloudBackupSyncing
    }
    
    var encryptionTypeIsUser: Bool {
        cloudBackup.encryptionTypeIsUser
    }

    var backupEncryption: CloudEncryptionType? {
        cloudBackup.backupEncryption
    }
    
    var isBackupOn: Bool {
        cloudBackup.isBackupEnabled
    }
    
    var exportEnabled: Bool {
        serviceListingInteractor.hasServices
    }
    
    var isCloudBackupConnected: Bool {
        cloudBackup.isBackupEnabled
    }
    
    var isBackupAvailable: Bool {
        cloudBackup.isBackupAvailable
    }
    
    func startMonitoring() {
        cloudBackup.startMonitoring()
    }
    
    func stopMonitoring() {
        cloudBackup.stopMonitoring()
    }
    
    func toggleBackup() {
        cloudBackup.toggleBackup()
    }
    
    var syncSuccessDate: Date? {
        cloudBackup.successSyncDate
    }
    
    func reloadKeys() {
        cloudBackup.disableBackup()
        cloudBackup.reloadKeys()
    }

    func disableAndForgetAll() {
        cloudBackup.debugDisableAndForgetAll()
    }

    var openBackupExportOnAppear: Bool {
        appStateInteractor.openBackupExportOnAppear
    }

    func setOpenBackupExportOnAppear(_ value: Bool) {
        appStateInteractor.setOpenBackupExportOnAppear(value)
    }
}

private extension BackupMenuModuleInteractor {
    func enableCloudBackup() {
        cloudBackup.enableBackup()
    }
    
    func disableCloudBackup() {
        cloudBackup.disableBackup()
    }
}
