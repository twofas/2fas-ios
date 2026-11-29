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

// sourcery: Mock
public protocol CloudBackupStateInteracting: AnyObject {
    var secretSyncError: ((String) -> Void)? { get set }
    
    func startMonitoring()
    func stopMonitoring()
    
    var isBackupEnabled: Bool { get }
    var isBackupAvailable: Bool { get }
    var iCloudState: CloudState { get }
    
    var stateChanged: Callback? { get set }
    
    var isCloudBackupSyncing: Bool { get }
    var isCloudBackupSynced: Bool { get }
    var encryptionTypeIsUser: Bool { get }
    var backupEncryption: CloudEncryptionType? { get }
    
    func toggleBackup()
    
    func enableBackup()
    func disableBackup()
    
    func erase(completion: @escaping ResultCallback)
    
    func synchronizeBackup()
    
    var successSyncDate: Date? { get }
    func saveSuccessSyncDate()
    func clearSaveSuccessSync()
    
    func exportKeys() -> (salt: Data, systemKey: Data)?
    func importKeys(salt: Data, systemKey: Data) -> CloudKeysImportResult
    func packKeys(salt: Data, systemKey: Data) -> Data?
    func unpackKeys(from jsonData: Data) -> (salt: Data, systemKey: Data)?
    func reloadKeys()
    func debugDisableAndForgetAll()
    func createEncryptionElements()
    var usesLocalSystemKey: Bool { get }
    func promoteLocalSystemKey() -> Bool

    var allServicesRemovedPending: Bool { get }
    func markAllServicesRemovedAsPending()
    func clearAllServicesRemovedPending()
}

/// Use one instance per use case
final class CloudBackupStateInteractor {
    private let mainRepository: MainRepository
    private let listenerID: CloudStateListenerID
    
    private var previousState: CloudState = .unknown
    private var isEnabled = false
    private var isAvailable = false
    
    var iCloudState: CloudState {
        mainRepository.cloudCurrentState
    }
    
    var stateChanged: Callback?
    
    init(mainRepository: MainRepository, listenerID: CloudStateListenerID) {
        self.mainRepository = mainRepository
        self.listenerID = listenerID
    }
    
    deinit {
        stopMonitoring()
    }
}

extension CloudBackupStateInteractor: CloudBackupStateInteracting {
    var secretSyncError: ((String) -> Void)? {
        get {
            mainRepository.secretSyncError
        }
        set {
            mainRepository.secretSyncError = newValue
        }
    }
    
    var isBackupEnabled: Bool { isEnabled }
    var isBackupAvailable: Bool { isAvailable }
    var isCloudBackupSynced: Bool { mainRepository.isCloudBackupSynced }
    var isCloudBackupSyncing: Bool { mainRepository.isCloudBackupSyncing }
    var encryptionTypeIsUser: Bool { mainRepository.cloudCurrentEncryption == .user }
    var backupEncryption: CloudEncryptionType? { mainRepository.cloudBackupEncryption }
    
    var successSyncDate: Date? {
        mainRepository.successSyncDate
    }
    
    func startMonitoring() {
        Log("CloudBackupStateInteractor - start monitoring, listenerID: \(listenerID)", module: .interactor)
        saveStates()
        stateChanged?()
        
        mainRepository.registerForCloudStateChanges({ [weak self] cloudState in
            Log(
                "CloudBackupStateInteractor - registerForCloudStateChanges, cloudState: \(cloudState)",
                module: .interactor
            )
            self?.stateUpdate(cloudState)
        }, id: listenerID)
    }
    
    func stopMonitoring() {
        Log("CloudBackupStateInteractor - stop monitoring, listenerID: \(listenerID)", module: .interactor)
        mainRepository.unregisterForCloudStageChanges(with: listenerID)
    }
    
    func toggleBackup() {
        Log("CloudBackupStateInteractor - toggleBackup", module: .interactor)
        if isEnabled {
            disableBackup()
        } else {
            enableBackup()
        }
    }
    
    func enableBackup() {
        Log("CloudBackupStateInteractor - enableBackup", module: .interactor)
        isAvailable = false
        stateChanged?()
        
        AppEventLog(.backupOn)
        mainRepository.enableCloudBackup()
    }
    
    func disableBackup() {
        Log("CloudBackupStateInteractor - disableBackup", module: .interactor)
        isAvailable = false
        stateChanged?()
        
        AppEventLog(.backupOff)
        mainRepository.disableCloudBackup()
    }
    
    func erase(completion: @escaping ResultCallback) {
        Log("CloudBackupStateInteractor - debug erase", module: .interactor)
        isEnabled = false
        stateChanged?()
        
        mainRepository.erase(completion: completion)
    }
    
    func synchronizeBackup() {
        Log("CloudBackupStateInteractor - synchronizeBackup", module: .interactor)
        mainRepository.synchronizeBackup()
    }
    
    func saveSuccessSyncDate() {
        Log("CloudBackupStateInteractor - saveSuccessSync", module: .interactor)
        mainRepository.saveSuccessSyncDate(Date())
    }
    
    func clearSaveSuccessSync() {
        Log("CloudBackupStateInteractor - clearSavesuccessSync", module: .interactor)
        mainRepository.saveSuccessSyncDate(nil)
    }
    
    func exportKeys() -> (salt: Data, systemKey: Data)? {
        mainRepository.cloudExportKeys()
    }
    
    func importKeys(salt: Data, systemKey: Data) -> CloudKeysImportResult {
        mainRepository.cloudImportKeys(salt: salt, systemKey: systemKey)
    }
    
    func packKeys(salt: Data, systemKey: Data) -> Data? {
        mainRepository.cloudPackKeys(salt: salt, systemKey: systemKey)
    }
    
    func unpackKeys(from jsonData: Data) -> (salt: Data, systemKey: Data)? {
        mainRepository.cloudUnpackKeys(from: jsonData)
    }
    
    func reloadKeys() {
        mainRepository.cloudReloadKeys()
    }

    func debugDisableAndForgetAll() {
        Log("CloudBackupStateInteractor - DEBUG disable and forget all", module: .interactor)
        mainRepository.cloudDebugDisableAndForgetAll()
        saveStates()
        stateChanged?()
    }

    func createEncryptionElements() {
        mainRepository.cloudCreateEncryptionElements()
    }

    var usesLocalSystemKey: Bool {
        mainRepository.cloudUsesLocalSystemKey
    }

    func promoteLocalSystemKey() -> Bool {
        mainRepository.cloudPromoteLocalSystemKey()
    }

    var allServicesRemovedPending: Bool {
        mainRepository.allServicesRemovedPending
    }

    func markAllServicesRemovedAsPending() {
        mainRepository.markAllServicesRemovedAsPending()
    }

    func clearAllServicesRemovedPending() {
        mainRepository.clearAllServicesRemovedPending()
    }
}

private extension CloudBackupStateInteractor {
    func stateUpdate(_ cloudState: CloudState) {
        Log("""
            "CloudBackupStateInteractor - cloudState, cloudState: \(cloudState), previousState: \(previousState)
            """, module: .interactor)
        guard cloudState != previousState else { return }
        
        saveStates()
        stateChanged?()
    }
    
    func saveStates() {
        isEnabled = mainRepository.isCloudBackupConnected
        isAvailable = isAvailableCheck()
        previousState = mainRepository.cloudCurrentState
        let error = checkError()
        Log("""
            CloudBackupStateInteractor - saveStates:
            isEnable: \(isEnabled)
            isAvailable: \(isAvailable)
            previousStat: \(previousState)
            error: \(String(describing: error))
            """, module: .interactor)
    }
    
    func isAvailableCheck() -> Bool {
        switch mainRepository.cloudCurrentState {
        // A backup that was stopped can be turned on again (it's tried once more) or off by the user
        // – and one that waits for space in iCloud can be turned off
        case .disabledNotAvailable(let reason): return reason.isStopOfTheBackup || reason == .overQuota
        case .unknown: return false
        default: return true
        }
    }
    
    func checkError() -> CloudState.NotAvailableReason? {
        switch mainRepository.cloudCurrentState {
        case .disabledNotAvailable(let reason):
            return reason
        default: return nil
        }
    }
}
