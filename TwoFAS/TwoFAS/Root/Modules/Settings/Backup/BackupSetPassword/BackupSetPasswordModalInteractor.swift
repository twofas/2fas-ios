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
import Data
import Common

protocol BackupSetPasswordModalInteracting: AnyObject {
    var syncSuccess: (() -> Void)? { get set }
    var syncFailure: ((CloudState.NotAvailableReason) -> Void)? { get set }
    
    func setPassword(_ password: String)
    func setApplayinChanges()
}

final class BackupSetPasswordModalInteractor {
    var syncSuccess: (() -> Void)?
    var syncFailure: ((CloudState.NotAvailableReason) -> Void)?
    
    private let syncMigrationInteractor: SyncMigrationInteracting
    private let cloudBackup: CloudBackupStateInteracting
    private let notificationCenter: NotificationCenter
    
    private var applyingChanges = false
    /// The password to set once the backup, which had stopped, is on and in sync again (a try after a failure)
    private var passwordWaitingForBackup: String?
    
    init(syncMigrationInteractor: SyncMigrationInteracting, cloudBackup: CloudBackupStateInteracting) {
        self.syncMigrationInteractor = syncMigrationInteractor
        self.cloudBackup = cloudBackup
        notificationCenter = .default
        notificationCenter.addObserver(
            self,
            selector: #selector(syncStateChanged),
            name: .syncStateChanged,
            object: nil
        )
    }
}

extension BackupSetPasswordModalInteractor: BackupSetPasswordModalInteracting {
    func setPassword(_ password: String) {
        switch syncMigrationInteractor.currentCloudState {
        case .enabled:
            syncMigrationInteractor.changePassword(password)
        case .disabledAvailable:
            setPasswordAfterTurningBackupOn(password)
        case .disabledNotAvailable(let reason) where reason.isStopOfTheBackup:
            setPasswordAfterTurningBackupOn(password)
        case .disabledNotAvailable(let reason):
            // iCloud isn't available – nothing would ever answer
            applyingChanges = false
            syncFailure?(reason)
        case .unknown:
            applyingChanges = false
            syncFailure?(.other)
        }
    }
    
    /// A try after a failure: the backup stopped with it. It's turned on again first – the password is set by
    /// the sync that follows the one that brings the backup back.
    private func setPasswordAfterTurningBackupOn(_ password: String) {
        Log("BackupSetPasswordModalInteractor - the backup is off, turning it on first", module: .interactor)
        passwordWaitingForBackup = password
        cloudBackup.enableBackup()
    }
    
    @objc
    private func syncStateChanged() {
        guard applyingChanges else { return }
        
        switch syncMigrationInteractor.currentCloudState {
        case .disabledNotAvailable(let reason):
            applyingChanges = false
            passwordWaitingForBackup = nil
            syncFailure?(reason)
        case .enabled(let sync):
            switch sync {
            case .synced:
                if let password = passwordWaitingForBackup {
                    // The backup is back – now the password
                    passwordWaitingForBackup = nil
                    syncMigrationInteractor.changePassword(password)
                    return
                }
                applyingChanges = false
                syncSuccess?()
            default: break
            }
        default: break
        }
    }
    
    func setApplayinChanges() {
        applyingChanges = true
    }
}
