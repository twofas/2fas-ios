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
import Common

public protocol SyncMigrationInteracting: AnyObject {
    var showMigrationToNewestVersion: (() -> Void)? { get set }
    var showiCloudIsEncryptedByUser: (() -> Void)? { get set }
    var showiCloudIsEncryptedBySystem: (() -> Void)? { get set }
    var showNeverVersionOfiCloud: (() -> Void)? { get set }
    var showMissingSystemKey: (() -> Void)? { get set }
    
    var migrationEndedSuccessfuly: (() -> Void)? { get set }
    var reencryptionEndedSuccessfuly: (() -> Void)? { get set }
    var migrationError: ((CloudState.NotAvailableReason) -> Void)? { get set }

    var showCantCreateEncryptionElements: (() -> Void)? { get set }
    var showMissingKey: ((CloudState.NotAvailableReason.EncryptionError) -> Void)? { get set }

    var currentEncryption: CloudEncryptionType { get }
    var currentCloudState: CloudState { get }
    
    func changePassword(_ password: String)
    func switchLocallyToUseSystemPassword()
    /// - Returns: `false` when the change can't be made – nothing is changed then.
    func migrateToSystemPassword() -> Bool
    func setMissingUserPassword(_ password: String)
    /// - Parameter completion: Called on the main thread; `false` when the password isn't the one the iCloud
    ///   backup is encrypted with.
    func recoverMissingUserKey(_ password: String, completion: @escaping (Bool) -> Void)
    /// Reports the problem the sync is stopped with now (if any) again – for a screen that appears after it happened
    func reportCurrentSyncProblem()
    /// Asks again for what the backup is stopped on now, when that is a password, a key of another kind or a
    /// newer version – for a screen that wasn't there when the sync stopped
    func reportCurrentSyncStop()
    func resumeBackupIfSystemKeyReturned() -> Bool
    
    /// The key of the password is derived off the main thread; `completion` is called on the main thread
    func verifyPassword(_ password: String, completion: @escaping (Bool) -> Void)
}

final class SyncMigrationInteractor {
    var currentEncryption: CloudEncryptionType {
        if let encryption = mainRepository.cloudCurrentEncryption {
            return encryption
        }
        Log("SyncMigrationInteractor: No current encryption", module: .interactor, severity: .error)
        return .system
    }
    
    var currentCloudState: CloudState {
        mainRepository.cloudCurrentState
    }
    
    var showMigrationToNewestVersion: (() -> Void)? {
        get {
            mainRepository.cloudShowMigrationToNewestVersion
        }
        set {
            mainRepository.cloudShowMigrationToNewestVersion = newValue
        }
    }
    var showiCloudIsEncryptedByUser: (() -> Void)? {
        get {
            mainRepository.cloudShowiCloudIsEncryptedByUser
        }
        set {
            mainRepository.cloudShowiCloudIsEncryptedByUser = newValue
        }
    }
    var showiCloudIsEncryptedBySystem: (() -> Void)? {
        get {
            mainRepository.cloudShowiCloudIsEncryptedBySystem
        }
        set {
            mainRepository.cloudShowiCloudIsEncryptedBySystem = newValue
        }
    }
    var showNeverVersionOfiCloud: (() -> Void)? {
        get {
            mainRepository.cloudShowNeverVersionOfiCloud
        }
        set {
            mainRepository.cloudShowNeverVersionOfiCloud = newValue
        }
    }
    var showMissingSystemKey: (() -> Void)? {
        get {
            mainRepository.cloudShowMissingSystemKey
        }
        set {
            mainRepository.cloudShowMissingSystemKey = newValue
        }
    }
    
    var migrationEndedSuccessfuly: (() -> Void)? {
        get {
            mainRepository.cloudMigrationEndedSuccessfuly
        }
        set {
            mainRepository.cloudMigrationEndedSuccessfuly = newValue
        }
    }
    var reencryptionEndedSuccessfuly: (() -> Void)? {
        get {
            mainRepository.cloudReencryptionEndedSuccessfuly
        }
        set {
            mainRepository.cloudReencryptionEndedSuccessfuly = newValue
        }
    }
    var migrationError: ((CloudState.NotAvailableReason) -> Void)?

    var showCantCreateEncryptionElements: (() -> Void)?
    var showMissingKey: ((CloudState.NotAvailableReason.EncryptionError) -> Void)?

    private let mainRepository: MainRepository
    private let notificationCenter: NotificationCenter
    
    init(mainRepository: MainRepository) {
        self.mainRepository = mainRepository
        self.notificationCenter = .default
        notificationCenter.addObserver(
            self,
            selector: #selector(syncStateChanged),
            name: .syncStateChanged,
            object: nil
        )
    }
    
    deinit {
        notificationCenter.removeObserver(self)
    }
}

extension SyncMigrationInteractor: SyncMigrationInteracting {
    func changePassword(_ password: String) {
        mainRepository.cloudChangePassword(password)
    }
    
    func switchLocallyToUseSystemPassword() {
        mainRepository.cloudSwitchLocallyToUseSystemPassword()
    }
    
    func migrateToSystemPassword() -> Bool {
        mainRepository.cloudMigrateToSystemPassword()
    }
    
    func setMissingUserPassword(_ password: String) {
        mainRepository.cloudSetMissingUserPassword(password)
    }
    
    func recoverMissingUserKey(_ password: String, completion: @escaping (Bool) -> Void) {
        mainRepository.cloudRecoverMissingUserKey(password, completion: completion)
    }
    
    func reportCurrentSyncProblem() {
        guard case .disabledNotAvailable(.encryptionError(let encryptionError)) = mainRepository.cloudCurrentState
        else { return }
        report(encryptionError)
    }
    
    func reportCurrentSyncStop() {
        guard case .disabledNotAvailable(let reason) = mainRepository.cloudCurrentState else { return }
        switch reason {
        case .cloudEncryptedUser: showiCloudIsEncryptedByUser?()
        case .cloudEncryptedSystem: showiCloudIsEncryptedBySystem?()
        case .newerVersion: showNeverVersionOfiCloud?()
        case .overQuota, .disabledByUser, .useriCloudProblem, .error, .other, .incorrectService, .encryptionError:
            break
        }
    }
    
    func resumeBackupIfSystemKeyReturned() -> Bool {
        guard mainRepository.cloudSyncError == .encryptionError(encryptionError: .missingSystemKey) else {
            return false
        }
        // Right after the start of the app it isn't known yet whether iCloud is available – the backup is
        // turned on once it is. A backup that works, or is stopped on something else now, is left as it is.
        switch mainRepository.cloudCurrentState {
        case .disabledAvailable, .unknown, .disabledNotAvailable(.encryptionError(.missingSystemKey)): break
        case .enabled, .disabledNotAvailable: return false
        }
        // The keychain is read when the app starts – the key may have been delivered since
        mainRepository.cloudAdoptDeliveredSystemKey()
        guard mainRepository.cloudHasSharedSystemKey else { return false }
        Log(
            "SyncMigrationInteractor: the backup stopped on a missing system key, which is here now – turning "
            + "the backup on again",
            module: .interactor
        )
        mainRepository.enableCloudBackup()
        return true
    }
    
    func verifyPassword(_ password: String, completion: @escaping (Bool) -> Void) {
        mainRepository.cloudVerifyUserPassword(password, completion: completion)
    }
    
    @objc
    func syncStateChanged() {
        switch mainRepository.cloudCurrentState {
        case .disabledNotAvailable(.encryptionError(let encryptionError)):
            // Not an error of the migration – it has its own screen with what can be done about it
            report(encryptionError)
        case .disabledNotAvailable(let reason): migrationError?(reason)
        default: break
        }
    }
    
    private func report(_ encryptionError: CloudState.NotAvailableReason.EncryptionError) {
        switch encryptionError {
        case .cantCreateEncryptionElements: showCantCreateEncryptionElements?()
        // Which screen or alert it is, is decided where it's shown
        case .missingSystemKey, .missingUserKey, .missingAllKeys, .unreadableRecords:
            showMissingKey?(encryptionError)
        }
    }
}
