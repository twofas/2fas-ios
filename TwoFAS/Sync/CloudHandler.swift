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

import UIKit
#if os(iOS)
import Common
#elseif os(watchOS)
import CommonWatch
#endif

public enum CloudCurrentState: Equatable {
    public enum NotAvailableReason: Equatable {
        public enum EncryptionError: Equatable {
            case cantCreateEncryptionElements
            case missingSystemKey
            case missingUserKey
            case missingAllKeys
            case unreadableRecords
        }
        
        case overQuota
        case disabledByUser
        case useriCloudProblem
        case error(error: NSError?)
        case other
        case newerVersion
        case incorrectService(serviceName: String)
        case cloudEncryptedUser
        case cloudEncryptedSystem
        case encryptionError(encryptionError: EncryptionError)

        /// The backup was stopped by something only the user can do something about (a missing key or password,
        /// a newer version, a service that can't be saved) – unlike iCloud not being available. The reason stays
        /// until the user turns the backup on (it's tried again) or off.
        var isStopOfTheBackup: Bool {
            switch self {
            case .newerVersion, .incorrectService, .cloudEncryptedUser, .cloudEncryptedSystem, .encryptionError:
                true
            case .overQuota, .disabledByUser, .useriCloudProblem, .error, .other:
                false
            }
        }
    }
    
    public enum Sync: Equatable {
        case syncing // in progress
        case synced // all done
        // case error(error: NSError) <- not used. Sync restarts itself
    }
    
    case unknown
    case disabledNotAvailable(reason: NotAvailableReason)
    case disabledAvailable
    case enabled(sync: Sync)
    
    public var toCloudState: CloudState {
        switch self {
        case .unknown:
            return .unknown
        case .disabledNotAvailable(let reason):
            switch reason {
            case .overQuota:
                return .disabledNotAvailable(reason: .overQuota)
            case .disabledByUser:
                return .disabledNotAvailable(reason: .disabledByUser)
            case .error(let error):
                return .disabledNotAvailable(reason: .error(error: error))
            case .useriCloudProblem:
                return .disabledNotAvailable(reason: .useriCloudProblem)
            case .other:
                return .disabledNotAvailable(reason: .other)
            case .incorrectService(let serviceName):
                return .disabledNotAvailable(reason: .incorrectService(serviceName: serviceName))
            case .newerVersion:
                return .disabledNotAvailable(reason: .newerVersion)
            case .cloudEncryptedUser:
                return .disabledNotAvailable(reason: .cloudEncryptedUser)
            case .cloudEncryptedSystem:
                return .disabledNotAvailable(reason: .cloudEncryptedSystem)
            case .encryptionError(let encryptionError):
                return .disabledNotAvailable(reason: .encryptionError(encryptionError: {
                    switch encryptionError {
                    case .cantCreateEncryptionElements: .cantCreateEncryptionElements
                    case .missingSystemKey: .missingSystemKey
                    case .missingUserKey: .missingUserKey
                    case .missingAllKeys: .missingAllKeys
                    case .unreadableRecords: .unreadableRecords
                    }
                }()))
            }
        case .disabledAvailable:
            return .disabledAvailable
        case .enabled(let sync):
            switch sync {
            case .syncing:
                return .enabled(sync: .syncing)
            case .synced:
                return .enabled(sync: .synced)
            }
        }
    }
}

public typealias CloudHandlerStateListener = (CloudCurrentState) -> Void

public protocol CloudHandlerType: AnyObject {
    typealias StateChange = (CloudCurrentState) -> Void
    typealias UserToggledState = (Bool) -> Void
    typealias SecretSyncError = (String) -> Void
    typealias SetSystemEncryption = () -> Void
    
    func registerForStateChange(_ listener: @escaping CloudHandlerStateListener, with id: String)
    func didReceiveRemoteNotification(
        userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (BackgroundFetchResult) -> Void
    )
    func unregisterForStateChange(id: String)
    
    var userToggledState: UserToggledState? { get set }
    var currentState: CloudCurrentState { get }
    var purgeUserEncryptionKey: (() -> Void)? { get set }
    var setSystemEncryption: SetSystemEncryption? { get set }
    var isConnected: Bool { get }
    var isSynced: Bool { get }
    var isSyncing: Bool { get }
    var secretSyncError: SecretSyncError? { get set }
    func checkState()
    func synchronize()
    func enable()
    func disable(notify: Bool)
    func setTimeOffset(_ offset: Int)
    func resetStateBeforeSync()
    func erase(completion: @escaping ResultCallback)
    func syncCouldNotStart()
    func debugDisableAndClearState()
}

final class CloudHandler: CloudHandlerType {
    var stateChange: StateChange?
    var secretSyncError: SecretSyncError?
    var purgeUserEncryptionKey: Callback?
    var setSystemEncryption: SetSystemEncryption?
    
    private let cloudAvailability: CloudAvailabilityChecking
    private let syncHandler: SyncHandler
    private let clearHandler: ClearHandler
    private let itemHandler: ItemHandler
    private let cloudKit: CloudKitSyncing
    private let mergeHandler: MergeHandler
    private let migrationHandler: MigrationHandling
    private let requirementCheckHandler: RequirementCheckHandling
    private let zoneManager: ZoneManaging
    private let infoHandler: InfoHandler
    
    private let notificationCenter = NotificationCenter.default
    
    private var isClearing = false
    
    private var listeners: [String: CloudHandlerStateListener] = [:]
    private var shouldResetState = false
    
    private(set) var currentState: CloudCurrentState = .unknown {
        didSet {
            Log("Cloud Handler - state change \(currentState)", module: .cloudSync)
            DispatchQueue.main.async {
                self.listeners.forEach { $0.value(self.currentState) }
            }
            notificationCenter.post(name: .syncStateChanged, object: nil)
        }
    }
    
    var userToggledState: UserToggledState?
    
    init(
        cloudAvailability: CloudAvailabilityChecking,
        syncHandler: SyncHandler,
        itemHandler: ItemHandler,
        cloudKit: CloudKitSyncing,
        mergeHandler: MergeHandler,
        migrationHandler: MigrationHandling,
        requirementCheckHandler: RequirementCheckHandling,
        zoneManager: ZoneManaging,
        infoHandler: InfoHandler
    ) {
        self.cloudAvailability = cloudAvailability
        self.syncHandler = syncHandler
        self.itemHandler = itemHandler
        self.cloudKit = cloudKit
        self.mergeHandler = mergeHandler
        self.migrationHandler = migrationHandler
        self.requirementCheckHandler = requirementCheckHandler
        self.zoneManager = zoneManager
        self.infoHandler = infoHandler
        self.clearHandler = ClearHandler()
        
        cloudAvailability.availabilityCheckResult = { [weak self] resultStatus in
            self?.availabilityCheckResult(resultStatus)
        }
        
        syncHandler.startedSync = { [weak self] in self?.startedSync() }
        syncHandler.finishedSync = { [weak self] in self?.finishedSync() }
        syncHandler.otherError = { [weak self] error in self?.otherError(error) }
        syncHandler.unreadableRecordsFound = { [weak self] in
            self?.encryptionError(.unreadableRecords)
        }
        syncHandler.identifierKeyUnavailable = { [weak self] in
            self?.encryptionError(.cantCreateEncryptionElements)
        }
        syncHandler.quotaExceeded = { [weak self] in self?.quotaError() }
        syncHandler.userDisabledCloud = { [weak self] in self?.disabledByUser() }
        syncHandler.useriCloudProblem = { [weak self] in self?.useriCloudProblem() }
        itemHandler.secretError = { [weak self] in
            self?.incorrectService(serviceName: $0)
            self?.secretSyncError?($0)
        }
        
        requirementCheckHandler.newerVersion = { [weak self] in self?.newerVersionOfCloud() }
        requirementCheckHandler.cloudEncrypted = { [weak self] in self?.cloudIsEncrypted($0) }
        requirementCheckHandler.encryptionError = { [weak self] in self?.encryptionError($0) }
    }
    
    func registerForStateChange(_ listener: @escaping CloudHandlerStateListener, with id: String) {
        listeners[id] = listener
    }
    
    func unregisterForStateChange(id: String) {
        listeners.removeValue(forKey: id)
    }
    
    func checkState() {
        Log("Cloud Handler - checking state", module: .cloudSync)
        cloudAvailability.checkAvailability()
    }
    
    func synchronize() {
        Log("Cloud Handler -  Got Synchronize action", module: .cloudSync)
        if shouldResetState {
            Log("Cloud Handler - Reseting state", module: .cloudSync)
            shouldResetState = false
            resetBeforeMigration()
        }
        guard !isWaitingAfterQuotaError else {
            Log("Cloud Handler -  over quota, not trying again yet", module: .cloudSync)
            return
        }
        switch currentState {
        case .disabledNotAvailable(let reason) where reason.isStopOfTheBackup:
            // Checking whether iCloud is available says nothing about it – and would replace the reason with
            // "turned off", as if the user had done it. It stays until the user turns the backup on or off.
            Log("Cloud Handler -  the backup was stopped, not syncing", module: .cloudSync)
        case .unknown, .disabledNotAvailable:
            Log("Cloud Handler -  unknown state on synchronize", module: .cloudSync)
            checkState()
        case .enabled:
            Log("Cloud Handler -  is enabled - syncing", module: .cloudSync)
            sync()
        case .disabledAvailable:
            Log("Cloud Handler -  Can't synchronize if cloud is disabled", module: .cloudSync)
        }
    }
    
    func enable() {
        Log("Cloud Handler - Got Enable action", module: .cloudSync)
        switch currentState {
        case .enabled:
            ConstStorage.cloudEnabled = true
            userToggledState?(true)
            Log("Cloud Handler - Can't enable again!", module: .cloudSync)
        case .disabledAvailable:
            Log("Cloud Handler - enable and state is disabledAvailable - enabling!", module: .cloudSync)
            setEnabled()
            userToggledState?(true)
            sync()
        case .disabledNotAvailable(let reason) where reason.isStopOfTheBackup:
            // The backup was stopped (a missing key or password, a newer version, a service that can't be
            // saved), not turned off, and the user did something about it: the sync checks again – and stops
            // on the same reason if nothing changed
            Log("Cloud Handler - enable after the backup was stopped - trying again", module: .cloudSync)
            setEnabled()
            userToggledState?(true)
            sync()
        case .disabledNotAvailable:
            Log("Cloud Handler - Can't enable if cloud is not available", module: .cloudSync)
        case .unknown:
            Log("Cloud Handler - enable and state is unknown - enabling after check!", module: .cloudSync)
            setEnabled()
            userToggledState?(true)
            checkState()
        }
    }
    
    func disable(notify: Bool = true) {
        Log("Cloud Handler - Got Disable action", module: .cloudSync)
        switch currentState {
        case .enabled, .unknown:
            Log("Cloud Handler - is enabled - disabling", module: .cloudSync)
            clearAll()
            if notify {
                userToggledState?(false)
            }
            currentState = .disabledAvailable
        case .disabledAvailable:
            Log("Cloud Handler - Can't disable again!", module: .cloudSync)
        case .disabledNotAvailable(let reason) where reason.isStopOfTheBackup || reason == .overQuota:
            // Also with a full iCloud – the backup is still on then, only waiting for space
            Log("Cloud Handler - the backup was stopped - turning it off", module: .cloudSync)
            clearAll()
            if notify {
                userToggledState?(false)
            }
            currentState = .disabledAvailable
        case .disabledNotAvailable:
            Log("Cloud Handler - Can't disable not available", module: .cloudSync)
        }
    }
    
    func didReceiveRemoteNotification(
        userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (BackgroundFetchResult) -> Void
    ) {
        switch currentState {
        case .enabled:
            Log("Cloud Handler - we have a notification and we're in enabled state!", module: .cloudSync)
            syncHandler.didReceiveRemoteNotification(userInfo: userInfo, fetchCompletionHandler: completionHandler)
#if os(watchOS)
        case .disabledNotAvailable(reason: .cloudEncryptedUser), .disabledNotAvailable(reason: .cloudEncryptedSystem):
            synchronize()
            completionHandler(.noData)
#endif
        default:
            Log("Cloud Handler - we have a notification but we're in a state \(currentState)", module: .cloudSync)
            // The system has to hear that the push was handled, or it delivers the next ones less often
            completionHandler(.noData)
            return
        }
    }
    
    var isConnected: Bool {
        switch currentState {
        case .enabled: return true
        default: return false
        }
    }
    
    func resetStateBeforeSync() {
        shouldResetState = true
    }
    
    var isSynced: Bool {
        switch currentState {
        case .enabled(let sync):
            switch sync {
            case .synced: return true
            default: return false
            }
        default: return false
        }
    }
    
    var isSyncing: Bool {
        switch currentState {
        case .unknown: false
        case .disabledNotAvailable: false
        case .disabledAvailable: false
        case .enabled(let sync):
            switch sync {
            case .syncing: true
            case .synced: false
            }
        }
    }
    
    func setTimeOffset(_ offset: Int) {
        mergeHandler.setTimeOffset(offset)
    }

    func syncCouldNotStart() {
        Log("Cloud Handler - the sync couldn't start", module: .cloudSync)
        guard case .disabledNotAvailable = currentState else {
            Log("Cloud Handler - state \(currentState) kept", module: .cloudSync)
            return
        }
        currentState = .disabledNotAvailable(reason: .error(error: nil))
    }
    
    // MARK: - Erasing

    func debugDisableAndClearState() {
        Log("Cloud Handler - DEBUG disable and clear state", module: .cloudSync)
        clearAll()
        infoHandler.purge()
        ConstStorage.clearZone()
        currentState = .disabledAvailable
    }

    func erase(completion: @escaping ResultCallback) {
        Log("Cloud Handler - erase", module: .cloudSync)
        isClearing = true
        // The sync stops while the cloud is erased. The backup itself is turned off only once that worked: an
        // erase that failed leaves it as it was, with the key of the user's password.
        let wasSyncing = isEnabled
        syncHandler.clearCacheAndDisable()
        
        clearHandler.erase { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    Log("Cloud Handler - did erase", module: .cloudSync)

                    self?.setDisabled()
                    self?.cloudAvailability.clear()
                    self?.currentState = .disabledAvailable
                    self?.syncHandler.clearCacheAndDisable()
                    self?.migrationHandler.restartAfterVaultWasRetired()
                    self?.setSystemEncryption?()
                    // Every vault was erased – the next sync starts the current one clean
                    ConstStorage.cloudMigratedToV4 = true
                    ConstStorage.oldVaultsRetirementPending = false
                    ConstStorage.vaultMigrationInProgress = false
                    
                    completion(.success(()))
                case .failure(let error):
                    Log("Cloud Handler - error while erasing: \(error)", module: .cloudSync)
                    
                    if wasSyncing {
                        // Nothing was erased – the backup goes on, from a full fetch
                        self?.syncHandler.firstStart()
                        self?.sync()
                    }
                    completion(.failure(error))
                }
                self?.isClearing = false
            }
        }
    }
    
    // MARK: - Private

    private func resetBeforeMigration() {
        Log("Cloud Handler - resetBeforeMigration", module: .cloudSync)
        syncHandler.firstStart()
    }
    
    private func availabilityCheckResult(_ resultStatus: CloudAvailabilityStatus) {
        Log("Cloud Handler - availabilityCheckResult \(resultStatus)", module: .cloudSync)
        switch resultStatus {
        case .available:
            if isEnabled {
                sync()
            } else if case .enabled = currentState {
                // A sync started with a password or a key that was just given: the backup is saved as turned
                // on only once it ends well. Taken for a backup that is off, it would never be saved as on –
                // shown as working, and off after the app is started again.
                Log("Cloud Handler - a sync with a given key is in progress, state kept", module: .cloudSync)
            } else if case .disabledNotAvailable(let reason) = currentState, reason.isStopOfTheBackup {
                // iCloud being available says nothing about what the backup stopped on (a missing key or
                // password, a newer version): the reason stays until the user turns the backup on or off.
                // Replaced with "turned off", the backup would look as if the user had done it.
                Log("Cloud Handler - the backup was stopped, the reason is kept", module: .cloudSync)
            } else {
                currentState = .disabledAvailable
            }
        case .accountChanged:
            // Also while the backup is off – it may be turned on with this account later
            syncHandler.accountChanged()
            if isEnabled {
                Log("Cloud Handler - account changed - clearing all, first start", module: .cloudSync)
                clearCache()
                syncHandler.firstStart()
                sync()
            } else {
                currentState = .disabledAvailable
            }
        case .error(let error):
            availabilityUnknown(error)
            
        case .notAvailable:
            clearAll()
            currentState = .disabledNotAvailable(reason: .other)
        }
    }
    
    private func sync() {
        Log("Cloud Handler - Sync", module: .cloudSync)
        syncHandler.synchronize()
    }
    
    private func clearCache() {
        Log("Cloud Handler - clear cache", module: .cloudSync)
        cloudAvailability.clear()
        syncHandler.clearCacheAndDisable()
    }
    
    private func clearAll() {
        Log("Cloud Handler - clear all", module: .cloudSync)
        setDisabled()
        clearCache()
    }
    
    // MARK: -
    
    private func setEnabled() {
        Log("Cloud Handler - Set Enabled", module: .cloudSync)
        ConstStorage.cloudEnabled = true
        syncHandler.firstStart()
    }
    
    /// - Parameter purgingUserKey: `false` when the backup stops only until a missing key is brought back – the
    ///   keys this device still has (and the list of paired watches) are what the user gets back to then.
    private func setDisabled(purgingUserKey: Bool = true) {
        Log("Cloud Handler - Set Disabled", module: .cloudSync)
        ConstStorage.cloudEnabled = false
        if purgingUserKey {
            purgeUserEncryptionKey?()
        }
        notificationCenter.post(name: .clearSyncCompletedSuccessfuly, object: nil)
    }
    
    private var isEnabled: Bool { ConstStorage.cloudEnabled }
    
    // MARK: -
    
    private func startedSync() {
        Log("Cloud Handler - Started Sync", module: .cloudSync)
        currentState = .enabled(sync: .syncing)
    }
    
    private func finishedSync() {
        Log("Cloud Handler - Finished Sync", module: .cloudSync)
        currentState = .enabled(sync: .synced)
        
        if isClearing {
            return
        } else {
            notificationCenter.post(name: .syncCompletedSuccessfuly, object: nil)
        }
    }
    
    /// The iCloud storage is full. Nothing is disabled or removed – Sync stays enabled, the user's encryption key and
    /// the changes waiting to be sent are kept. Syncing is tried again (see `synchronize()`) and works as soon as
    /// there's space.
    private func quotaError() {
        Log("Cloud Handler - Quota Error", module: .cloudSync)
        cloudAvailability.clear()
        lastQuotaError = Date()
        currentState = .disabledNotAvailable(reason: .overQuota)
    }
    
    /// While the storage is full, syncing isn't tried more often than this – every try ends with the same error
    /// shown to the user
    private static let quotaRetryInterval: TimeInterval = 60 * 60
    private var lastQuotaError: Date?
    
    private var isWaitingAfterQuotaError: Bool {
        guard case .disabledNotAvailable(reason: .overQuota) = currentState, let lastQuotaError else { return false }
        return Date().timeIntervalSince(lastQuotaError) < Self.quotaRetryInterval
    }
    
    private func disabledByUser() {
        Log("Cloud Handler - Disabled by User", module: .cloudSync)
        clearAll()
        currentState = .disabledNotAvailable(reason: .disabledByUser)
    }
    
    private func useriCloudProblem() {
        Log("Cloud Handler - User has iCloud problem", module: .cloudSync)
        clearAll()
        currentState = .disabledNotAvailable(reason: .useriCloudProblem)
    }
    
    private func otherError(_ error: NSError?) {
        Log("Cloud Handler - Other Error \(String(describing: error))", module: .cloudSync)
        clearAll()
        currentState = .disabledNotAvailable(reason: .error(error: error))
    }
    
    private func availabilityUnknown(_ error: NSError) {
        Log("Cloud Handler - availability couldn't be checked: \(error.domain) \(error.code)", module: .cloudSync)
        guard !isEnabled else { return }
        currentState = .disabledNotAvailable(reason: .error(error: error))
    }
    
    private func incorrectService(serviceName: String) {
        Log("Cloud Handler - Incorrect Service Error", module: .cloudSync)
        clearAll()
        currentState = .disabledNotAvailable(reason: .incorrectService(serviceName: serviceName))
    }
    
    private func newerVersionOfCloud() {
        Log("Cloud Handler - newer version of cloud", module: .cloudSync)
        clearAll()
        currentState = .disabledNotAvailable(reason: .newerVersion)
    }
    
    private func cloudIsEncrypted(_ encryptionType: Info.Encryption?) {
        Log("Cloud Handler - cloud is encrypted", module: .cloudSync)
        // A cloud that went back to the system key: this device still uses the password, and that is what
        // tells "switch to the system key" from "the system key is missing". The key of the password is
        // dropped when the user switches.
        setDisabled(purgingUserKey: encryptionType == .user)
        cloudAvailability.clear()
        switch encryptionType {
        case .system, .none:
            currentState = .disabledNotAvailable(reason: .cloudEncryptedSystem)
        case .user:
            currentState = .disabledNotAvailable(reason: .cloudEncryptedUser)
        }
    }
    
    private func encryptionError(_ error: EncryptionError) {
        Log("Cloud Handler - encryption error", module: .cloudSync)
        setDisabled(purgingUserKey: false)
        cloudAvailability.clear()
        switch error {
        case .cantCreateEncryptionElements:
            currentState =
                .disabledNotAvailable(reason: .encryptionError(encryptionError: .cantCreateEncryptionElements))
        case .missingSystemKey:
            currentState =
                .disabledNotAvailable(reason: .encryptionError(encryptionError: .missingSystemKey))
        case .missingUserKey:
            currentState =
                .disabledNotAvailable(reason: .encryptionError(encryptionError: .missingUserKey))
        case .missingAllKeys:
            currentState =
                .disabledNotAvailable(reason: .encryptionError(encryptionError: .missingAllKeys))
        case .unreadableRecords:
            currentState =
                .disabledNotAvailable(reason: .encryptionError(encryptionError: .unreadableRecords))
        }
    }
}
