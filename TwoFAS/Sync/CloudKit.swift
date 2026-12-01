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
import CloudKit
#if os(iOS)
import UIKit
import Common
#elseif os(watchOS)
import CommonWatch
import WatchKit
#endif

/// What the sync needs from the cloud: the changes of the current zone since the last time, and a way to save
/// and delete records in it. `CloudKit` talks to iCloud; the tests of the sync use a stand-in.
///
/// Every callback is called on the main thread.
protocol CloudKitSyncing: AnyObject {
    /// The records that were deleted in the cloud – before `fetchFinishedSuccessfuly`
    var deletedEntries: CloudKit.DeletedEntries? { get set }
    /// The records that were created or changed in the cloud – before `fetchFinishedSuccessfuly`
    var updatedEntries: CloudKit.UpdatedEntries? { get set }
    /// What is cached can't be trusted any more – everything is fetched again
    var deleteAllEntries: Callback? { get set }
    
    var quotaExceeded: Callback? { get set }
    var userDisablediCloud: Callback? { get set }
    var useriCloudProblem: Callback? { get set }
    var userLoggedOut: Callback? { get set }
    var resetStack: Callback? { get set }
    var abortSync: Callback? { get set }
    
    var fetchFinishedSuccessfuly: Callback? { get set }
    var changesSavedSuccessfuly: Callback? { get set }
    
    var container: CKContainer! { get }
    
    func initialize()
    /// Fetches what changed in the current zone
    func cloudSync()
    /// One operation: all of it is applied or none
    func modifyRecord(recordsToSave: [CKRecord]?, recordIDsToDelete: [CKRecord.ID]?)
    func clear()
    func resetTokens()
}

final class CloudKit: CloudKitSyncing {
    typealias DeletedEntries = ([(name: String, type: String)]) -> Void
    typealias UpdatedEntries = ([CKRecord]) -> Void
    typealias OtherError = (Error) -> Void
    
    private typealias ContinueOperation = () -> Void
    
    var deletedEntries: DeletedEntries?
    var updatedEntries: UpdatedEntries?
    var deleteAllEntries: Callback?
    
    var quotaExceeded: Callback?
    var userDisablediCloud: Callback?
    var useriCloudProblem: Callback?
    var userLoggedOut: Callback?
    var resetStack: Callback?
    var abortSync: Callback?
    
    var fetchFinishedSuccessfuly: Callback?
    var changesSavedSuccessfuly: Callback?
        
    private let notificationIdentifier = "Vault1Modified"
    private let errorParser = CloudKitErrorParser()
    
    private weak var operation: Operation?
    
    private var database: CKDatabase!
    private(set) var container: CKContainer!
    
    /// Identifies the retry that is waiting. `nil` – none, or it was called off.
    private var scheduledRetry: UUID?
    private var zoneUpdated = false
    /// The fetch of the zone's changes ended with an error (see `recordZoneFetchResultBlock`)
    private var zoneFetchFailed = false
    /// An error nothing is known about is tried again after this long (doubled with every retry in a row)
    private static let unknownErrorRetry: TimeInterval = 30
    private var changedRecords: [CKRecord] = []
    private var deletedRecords: [DeletedItem] = []
    
    private var collectedActions: [CloudKitAction] = []
    private var consecutiveRetries = 0
    
    private let syncTokenHandler = SyncTokenHandler()
    /// Everything this class keeps between the steps of a sync – the fetched records, the collected errors, the
    /// current operation, the retries – is read and changed only on this queue: the calls from outside and every
    /// block of an operation (CloudKit calls them on queues of its own) hop onto it. What goes out (the
    /// callbacks) goes to the main queue.
    private let stateQueue = DispatchQueue(label: "com.2fas.cloudKit.state", qos: .utility)
    private let zoneManager: ZoneManaging
    
    init(zoneManager: ZoneManaging) {
        self.zoneManager = zoneManager
    }
    
    func initialize() {
        container = CKContainer(identifier: Config.containerIdentifier)
        database = container.privateCloudDatabase
    }
    
    func cloudSync() {
        Log("CloudKit - cloudSync()", module: .cloudSync)
        stateQueue.async { [weak self] in
            self?.startSync()
        }
    }
    
    /// On `stateQueue`
    private func startSync() {
        scheduledRetry = nil
        collectedActions = []
        zoneUpdated = false
        syncTokenHandler.prepare()
        Log(
            "CloudKit - starting with zone \(zoneManager.currentZoneID.zoneName). Zone created: "
            + "\(ConstStorage.zoneInitiated), subscribed: \(ConstStorage.notificationsInitiated), database "
            + "token: \(ConstStorage.databaseChangeToken != nil), zone token: "
            + "\(ConstStorage.zoneChangeToken != nil), retries in a row: \(consecutiveRetries)",
            module: .cloudSync
        )
        
        creatingCustomZone { [weak self] in
            self?.subscribeToChanges { [weak self] in
                self?.fetchDatabaseChanges { [weak self] in
                    self?.fetchZoneChanges()
                }
            }
        }
    }
    
    private func creatingCustomZone(continueOperation: @escaping ContinueOperation) {
        Log("CloudKit - entering zone creation", module: .cloudSync)
        guard !SyncAccess.onlyUpdatesServices else {
            // A vault that isn't there is simply empty for this device – it's never created by it
            continueOperation()
            return
        }
        guard !ConstStorage.zoneInitiated else { continueOperation(); return }
        Log("CloudKit - creating zone", module: .cloudSync)
        
        let zone = CKRecordZone(zoneID: zoneManager.currentZoneID)
        let operation = CKModifyRecordZonesOperation(recordZonesToSave: [zone], recordZoneIDsToDelete: [])
        
        operation.perRecordZoneSaveBlock = { [weak self] _, result in
            self?.stateQueue.async { [weak self] in
                Log("CloudKit - perRecordZoneSaveBlock", module: .cloudSync)
                switch result {
                case .success(let savedRecordZone):
                    if savedRecordZone == zone {
                        Log("CloudKit - perRecordZoneSaveBlock - zone initiated", module: .cloudSync)
                        self?.syncTokenHandler.setZoneInitiated()
                    } else {
                        Log("CloudKit - perRecordZoneSaveBlock - no zone, purging cache!", module: .cloudSync)
                        self?.purgeCache { [weak self] in
                            self?.retryAction()
                        }
                    }
                case .failure(let error):
                    self?.savePartialOperationError(error)
                    Log("CloudKit - perRecordZoneSaveBlock - handling error: \(error)", module: .cloudSync)
                }
            }
        }
        
        operation.modifyRecordZonesResultBlock = { [weak self] result in
            self?.stateQueue.async { [weak self] in
                Log("CloudKit - modifyRecordZonesResultBlock", module: .cloudSync)
                switch result {
                case .success:
                    Log("CloudKit - modifyRecordZonesResultBlock - success", module: .cloudSync)
                    self?.handleOperationResult(error: nil) {
                        continueOperation()
                    }
                case .failure(let error):
                    Log("CloudKit - modifyRecordZonesResultBlock - handling error: \(error)", module: .cloudSync)
                    self?.handleOperationResult(error: error)
                }
            }
        }
        operation.queuePriority = .high
        operation.qualityOfService = .userInitiated
        addOperationToDatabase(operation)
    }
    
    // also save to disk, guard and check on start if already done
    private func subscribeToChanges(continueOperation: @escaping ContinueOperation) {
        Log("CloudKit - subscribeToChanges - entering", module: .cloudSync)
        guard !ConstStorage.notificationsInitiated else { continueOperation(); return }
        Log("CloudKit - Subscribing to changes", module: .cloudSync)
        
        let subscription = CKDatabaseSubscription(subscriptionID: notificationIdentifier)
        
        let notificationInfo = CKSubscription.NotificationInfo()
        notificationInfo.shouldSendContentAvailable = true
        subscription.notificationInfo = notificationInfo
        
        let operation = CKModifySubscriptionsOperation(subscriptionsToSave: [subscription], subscriptionIDsToDelete: [])
        operation.queuePriority = .high
        operation.qualityOfService = .userInitiated
        
        operation.perSubscriptionSaveBlock = { [weak self] _, result in
            self?.stateQueue.async { [weak self] in
                switch result {
                case .success(let savedSubscription):
                    Log("CloudKit - perSubscriptionSaveBlock - no error", module: .cloudSync)
                    if savedSubscription == subscription {
                        Log("CloudKit - perSubscriptionSaveBlock - success", module: .cloudSync)
                        self?.syncTokenHandler.setNotificationsInitiated()
                    }
                    Log(
                        "CloudKit - perSubscriptionSaveBlock - Can't subscribe but there's no error",
                        module: .cloudSync
                    )
                case .failure(let error):
                    self?.savePartialOperationError(error)
                    Log("CloudKit - perSubscriptionSaveBlock - error: \(error)", module: .cloudSync)
                }
            }
        }
        
        operation.modifySubscriptionsResultBlock = { [weak self] result in
            self?.stateQueue.async { [weak self] in
                Log("CloudKit - modifySubscriptionsResultBlock", module: .cloudSync)
                switch result {
                case .success:
                    Log("CloudKit - modifySubscriptionsResultBlock - success", module: .cloudSync)
                    self?.handleOperationResult(error: nil) {
                        continueOperation()
                    }
                case .failure(let error):
                    Log("CloudKit - modifySubscriptionsResultBlock - error: \(error)", module: .cloudSync)
                    self?.handleOperationResult(error: error)
                }
            }
        }
        
        addOperationToDatabase(operation)
    }
    
    private func fetchDatabaseChanges(continueOperation: @escaping ContinueOperation) {
        // swiftlint:disable line_length
        Log("CloudKit - Fetching Server Notifications, token is set: \(ConstStorage.databaseChangeToken != nil)", module: .cloudSync)
        // swiftlint:enable line_length
        let operation = CKFetchDatabaseChangesOperation(previousServerChangeToken: ConstStorage.databaseChangeToken)
        operation.fetchAllChanges = true
        operation.recordZoneWithIDChangedBlock = { [weak self] recordZoneId in
            self?.stateQueue.async { [weak self] in
                self?.zoneChanged(with: recordZoneId)
            }
        }
        operation.recordZoneWithIDWasPurgedBlock = { [weak self] recordZoneId in
            self?.stateQueue.async { [weak self] in
                self?.zoneWasPurged(with: recordZoneId)
            }
        }
        operation.recordZoneWithIDWasDeletedBlock = { [weak self] recordZoneId in
            self?.stateQueue.async { [weak self] in
                self?.zoneWasDeleted(with: recordZoneId)
            }
        }
        operation.fetchDatabaseChangesResultBlock = { [weak self] result in
            self?.stateQueue.async { [weak self] in
                Log("CloudKit - fetchDatabaseChangesResultBlock", module: .cloudSync)
                switch result {
                case .success((let serverChangeToken, _ )):
                    Log("CloudKit - fetchDatabaseChangesResultBlock - obtained new database token", module: .cloudSync)
                    self?.syncTokenHandler.setDatabaseChangeToken(serverChangeToken)
                    continueOperation()
                case .failure(let error):
                    Log("CloudKit - fetchDatabaseChangesResultBlock - error \(error)", module: .cloudSync)
                    self?.handleOperationResult(error: error)
                }
            }
        }
        
        addOperationToDatabase(operation)
    }
    
    private func fetchZoneChanges() {
        guard zoneUpdated else {
            Log("CloudKit - NO zone changes - exiting", module: .cloudSync)
            DispatchQueue.main.async {
                self.fetchFinishedSuccessfuly?()
                self.syncTokenHandler.commitChanges()
            }
            return
        }
        
        Log("CloudKit - clearing record changes", module: .cloudSync)
        clearRecordChanges()
        zoneFetchFailed = false
        
        // swiftlint:disable line_length
        Log(
            "CloudKit - fetching zone changes, token is set: \(ConstStorage.zoneChangeToken != nil), current zone: \(zoneManager.currentZoneID)",
            module: .cloudSync
        )
        // swiftlint:enable line_length
        
        let operation = CKFetchRecordZoneChangesOperation(
            recordZoneIDs: [zoneManager.currentZoneID],
            configurationsByRecordZoneID: [
                zoneManager.currentZoneID: CKFetchRecordZoneChangesOperation.ZoneConfiguration(
                    previousServerChangeToken: ConstStorage.zoneChangeToken,
                    resultsLimit: nil,
                    desiredKeys: nil
                )
            ]
        )
        operation.fetchAllChanges = true
        operation.recordWasChangedBlock = { [weak self] recordID, result in
            self?.stateQueue.async { [weak self] in
                #if DEBUG
                Log("CloudKit - recordWasChangedBlock - recordID: \(recordID)", module: .cloudSync, save: false)
                #endif
                switch result {
                case .success(let record):
                    self?.recordChanged(record)
                case .failure(let error):
                    self?.savePartialOperationError(error)
                    Log("CloudKit - recordWasChangedBlock - errror: \(error)", module: .cloudSync)
                }
            }
        }
        operation.recordWithIDWasDeletedBlock = { [weak self] deletedRecordId, deletedRecordType in
            self?.stateQueue.async { [weak self] in
                self?.recordDeleted(deletedRecordId, of: deletedRecordType)
            }
        }
        operation.recordZoneChangeTokensUpdatedBlock = { [weak self] _, recordZoneToken, _ in
            self?.stateQueue.async { [weak self] in
                self?.recordZoneTokenUpdated(recordZoneToken)
            }
        }
        operation.recordZoneFetchResultBlock = { [weak self] _, result in
            self?.stateQueue.async { [weak self] in
                Log("CloudKit - recordZoneFetchResultBlock", module: .cloudSync)
                switch result {
                // The result of the zone is only noted here. What to do about an error is decided once, when
                // the whole operation ends (`fetchRecordZoneChangesResultBlock`) – decided here as well, an
                // error was handled twice: two purges, two retries running side by side, or a fetch that went
                // on over a cache that had just been purged.
                case .success((let serverChangeToken, _, _)):
                    Log("CloudKit - recordZoneFetchResultBlock - success", module: .cloudSync)
                    self?.recordZoneTokenUpdated(serverChangeToken)
                case .failure(let error):
                    Log("CloudKit - recordZoneFetchResultBlock - error: \(error)", module: .cloudSync)
                    self?.zoneFetchFailed = true
                    self?.savePartialOperationError(error)
                }
            }
        }
        operation.fetchRecordZoneChangesResultBlock = { [weak self] result in
            self?.stateQueue.async { [weak self] in
                Log("CloudKit - fetchRecordZoneChangesResultBlock", module: .cloudSync)
                switch result {
                case .success:
                    Log("CloudKit - fetchRecordZoneChangesResultBlock - success", module: .cloudSync)
                    if let self, zoneFetchFailed, collectedActions.isEmpty {
                        // The zone wasn't read and nothing says what to do about it: never taken for a fetch
                        // that brought nothing
                        collectedActions.append(.retry(after: Self.unknownErrorRetry))
                    }
                    self?.handleOperationResult(error: nil) { [weak self] in
                        self?.finishedFetchingZoneChange()
                    }
                case .failure(let error):
                    Log("CloudKit - fetchRecordZoneChangesResultBlock - error: \(error)", module: .cloudSync)
                    self?.handleOperationResult(error: error)
                }
            }
        }

        addOperationToDatabase(operation)
    }
    
    func modifyRecord(recordsToSave: [CKRecord]?, recordIDsToDelete: [CKRecord.ID]?) {
        stateQueue.async { [weak self] in
            self?.startModifyingRecords(recordsToSave: recordsToSave, recordIDsToDelete: recordIDsToDelete)
        }
    }
    
    /// On `stateQueue`
    private func startModifyingRecords(recordsToSave: [CKRecord]?, recordIDsToDelete: [CKRecord.ID]?) {
        // The last line of defence: `MergeHandler` never asks for a deletion on such a device
        if SyncAccess.onlyUpdatesServices, recordIDsToDelete?.isEmpty == false {
            Log(
                "CloudKit - deletions asked for on a device that never deletes. Dropped",
                module: .cloudSync,
                severity: .error
            )
        }
        let recordIDsToDelete = SyncAccess.onlyUpdatesServices ? nil : recordIDsToDelete
        Log(
            "CloudKit - modifyRecord \(recordsToSave?.count ?? 0), \(recordIDsToDelete?.count ?? 0)",
            module: .cloudSync
        )
        let operation = CKModifyRecordsOperation(recordsToSave: recordsToSave, recordIDsToDelete: recordIDsToDelete)
        operation.isAtomic = true
        operation.savePolicy = .ifServerRecordUnchanged
        operation.queuePriority = .high
        operation.qualityOfService = .userInitiated
        
        operation.perRecordDeleteBlock = { [weak self] recordID, result in
            self?.stateQueue.async { [weak self] in
                switch result {
                case .success:
                    #if DEBUG
                    Log("CloudKit - perRecordDeleteBlock - recordID: \(recordID)", module: .cloudSync, save: false)
                    #endif
                    // Without it the case is empty in a release build
                    // swiftlint:disable:next unneeded_break_in_switch
                    break
                case .failure(let error):
                    self?.savePartialOperationError(error)
                    Log("CloudKit - perRecordDeleteBlock - error: \(error)", module: .cloudSync)
                }
            }
        }
        operation.perRecordSaveBlock = { [weak self] recordID, result in
            self?.stateQueue.async { [weak self] in
                switch result {
                case .success(let record):
                    #if DEBUG
                    Log(
                        "CloudKit - perRecordSaveBlock - recordID: \(recordID),\n\nrecord: \(record)",
                        module: .cloudSync,
                        save: false
                    )
                    #endif
                    // Without it the case is empty in a release build
                    // swiftlint:disable:next unneeded_break_in_switch
                    break
                case .failure(let error):
                    self?.savePartialOperationError(error)
                    let nsError = error as NSError
                    Log(
                        "CloudKit - perRecordSaveBlock - error domain: \(nsError.domain), code: \(nsError.code)",
                        module: .cloudSync
                    )
                }
            }
        }
        operation.modifyRecordsResultBlock = { [weak self] result in
            self?.stateQueue.async { [weak self] in
                switch result {
                case .success:
                    Log("CloudKit - modifyRecordsResultBlock - success", module: .cloudSync)
                    self?.handleOperationResult(error: nil) { [weak self] in
                        self?.changesSaved()
                    }
                case .failure(let error):
                    Log("CloudKit - modifyRecordsResultBlock - error: \(error)", module: .cloudSync)
                    self?.handleOperationResult(error: error)
                }
            }
        }

        addOperationToDatabase(operation)
    }
    
    func clear() {
        Log("CloudKit - clear", module: .cloudSync)
        syncTokenHandler.prepare()
        stateQueue.async { [weak self] in
            guard let self else { return }
            clearRecordChanges()
            collectedActions = []
            scheduledRetry = nil
            cancelOperation()
        }
    }
    
    func resetTokens() {
        syncTokenHandler.clearZone()
    }
    
    /// On `stateQueue`
    private func cancelOperation() {
        operation?.cancel()
        operation = nil
    }
    
    // MARK: - ZONE
    
    private func zoneChanged(with zoneID: CKRecordZone.ID) {
        Log("CloudKit - Zone changed with ID: \(zoneID)", module: .cloudSync)
        
        if zoneID == zoneManager.currentZoneID {
            Log("CloudKit - zoneUpdated = true", module: .cloudSync)
            zoneUpdated = true
        }
    }
    
    private func zoneWasPurged(with zoneID: CKRecordZone.ID) {
        Log("CloudKit - Zone purged with ID: \(zoneID)", module: .cloudSync)
        
        if zoneID == zoneManager.currentZoneID {
            Log("CloudKit - zoneID == self.zoneID -> purgeCache", module: .cloudSync)
            purgeCache()
        }
    }
    
    private func zoneWasDeleted(with zoneID: CKRecordZone.ID) {
        Log("CloudKit - Zone DELETED with ID: \(zoneID)", module: .cloudSync)
        
        if zoneID == zoneManager.currentZoneID {
            Log("CloudKit - zoneID == self.zoneID -> purgeCache", module: .cloudSync)
            purgeCache()
            DispatchQueue.main.async {
                self.userDisablediCloud?()
            }
        }
    }
    
    private func addOperationToDatabase(_ operation: CKDatabaseOperation) {
        database.add(operation)
        self.operation = operation
    }
    
    // MARK: - Error handling
    
    private func savePartialOperationError(_ error: Error) {
        Log("CloudKit - partialOperationError: \(error)", module: .cloudSync)
        if let action = errorParser.handle(error: error as NSError) {
            collectedActions.append(action)
        }
    }
    
    /// An operation this class cancelled itself (`clear()`, a fetch that ended in the background)
    private static func isCancellation(_ error: Error) -> Bool {
        let error = error as NSError
        return error.domain == CKErrorDomain && error.code == CKError.Code.operationCancelled.rawValue
    }
    
    private func handleOperationResult(error: Error?, next: Callback? = nil) {
        Log("CloudKit - handleOperationResult: \(String(describing: error))", module: .cloudSync)
        if error == nil && collectedActions.isEmpty {
            consecutiveRetries = 0
            next?()
            return
        }
        if let error, let action = errorParser.handle(error: error as NSError) {
            collectedActions.append(action)
        }
        guard let mostImportant = collectedActions.sortedByImportance.last else {
            collectedActions = []
            if let error, !Self.isCancellation(error) {
                // An error with nothing to do about it would end the chain here, with the sync left as "in
                // progress" – no other could start until the backup is turned off or the app started again
                retryAction(backedOff(Self.unknownErrorRetry))
                return
            }
            next?()
            return
        }
        switch mostImportant {
        case .retry(let after): retryAction(backedOff(after))
        case .purgeAndRetry(let after):
            let after = backedOff(after)
            purgeCache { [weak self] in
                self?.retryAction(after)
            }
        case .resetAndRetry(let after):
            let after = backedOff(after)
            resetCache { [weak self] in
                self?.retryAction(after)
            }
        case .stop(let reason):
            purgeCache()
            DispatchQueue.main.async {
                switch reason {
                case .userDisablediCloud:
                    self.userDisablediCloud?()
                case .iCloudProblem:
                    self.useriCloudProblem?()
                case .quotaExceeded:
                    self.quotaExceeded?()
                case .notLoggedIn:
                    self.userLoggedOut?()
                }
            }
        }
        collectedActions = []
    }
    
    // MARK: - RECORDS
    
    private func clearRecordChanges() {
        Log("CloudKit - clearRecordChanges", module: .cloudSync)
        changedRecords = []
        deletedRecords = []
    }
    
    private func recordChanged(_ changedRecord: CKRecord) {
        #if DEBUG
        Log("Record: \(changedRecord)", module: .cloudSync, save: false)
        #endif
        changedRecords.append(changedRecord)
    }
    
    private func recordDeleted(_ deletedRecord: CKRecord.ID, of type: CKRecord.RecordType) {
        #if DEBUG
        Log("Record: \(deletedRecord)", module: .cloudSync, save: false)
        #endif
        let record = DeletedItem(record: deletedRecord, type: type)
        deletedRecords.append(record)
    }
    
    private func recordZoneTokenUpdated(_ token: CKServerChangeToken?) {
        guard let token else {
            Log("CloudKit - New token for zone should be received but there was none!", module: .cloudSync)
            return
        }
        Log("CloudKit - New token for zone received", module: .cloudSync)
        syncTokenHandler.setZoneChangeToken(token)
    }
    
    private func finishedFetchingZoneChange() {
        let changedByType = Dictionary(grouping: changedRecords, by: \.recordType)
            .map { "\($0.key): \($0.value.count)" }
            .sorted()
            .joined(separator: ", ")
        Log(
            "CloudKit - finishedFetchingZoneChange. Changed: \(changedRecords.count) (\(changedByType)), "
            + "deleted: \(deletedRecords.count)",
            module: .cloudSync
        )
        zoneUpdated = false
        // Handed over to the main queue – nothing of the state is read there
        let deletedRecords = deletedRecords
        let changedRecords = changedRecords
        clearRecordChanges()
        
        DispatchQueue.main.async {
            #if os(iOS)
            let isInBackground = UIApplication.shared.applicationState == .background
            #elseif os(watchOS)
            let isInBackground = WKApplication.shared().applicationState == .background
                || WKApplication.shared().applicationState == .inactive
            #endif
            if isInBackground {
                self.abortSync?()
                self.syncTokenHandler.prepare()
                self.stateQueue.async {
                    self.cancelOperation()
                }
                return
            }
            
            if !deletedRecords.isEmpty {
                Log("CloudKit - deletedRecords not empty", module: .cloudSync)
                self.deletedEntries?(deletedRecords.map { (name: $0.record.recordName, type: $0.type) })
            }
            
            if !changedRecords.isEmpty {
                Log("CloudKit - changedRecords not empty", module: .cloudSync)
                self.updatedEntries?(changedRecords)
            }

            self.fetchFinishedSuccessfuly?()
            self.syncTokenHandler.commitChanges()
        }
    }
    
    private func changesSaved() {
        Log("CloudKit - Changes were saved successfully", module: .cloudSync)
        DispatchQueue.main.async {
            self.changesSavedSuccessfuly?()
        }
    }
    
    private func resetCache(cacheReseted: Callback? = nil) {
        DispatchQueue.main.async {
            self.resetStack?()
            self.stateQueue.async {
                self.purgeCache {
                    cacheReseted?()
                }
            }
        }
    }
    
    private func purgeCache(cachePurged: Callback? = nil) {
        Log("CloudKit - Purging cache", module: .cloudSync)
        syncTokenHandler.clearZone()
        clearRecordChanges()
        zoneUpdated = false
        Log("CloudKit - Deleting all entries in sync cache", module: .cloudSync)
        DispatchQueue.main.async {
            self.deleteAllEntries?()
            cachePurged?()
        }
    }
    
    /// The delay doubled for every retry in a row (2 s, 4 s, 8 s … up to 30 min): an error that keeps coming back –
    /// e.g. a zone that can't be created while the storage is full – mustn't be retried every 2 seconds forever.
    /// Reset by an operation that succeeds.
    private func backedOff(_ retryIn: TimeInterval) -> TimeInterval {
        let delay = CloudKitRetryBackoff.delay(for: retryIn, consecutiveRetries: consecutiveRetries)
        consecutiveRetries += 1
        return delay
    }
    
    private func retryAction(_ retryIn: TimeInterval = 2.0) {
        Log("CloudKit - Preparing to retry sync in \(retryIn)", module: .cloudSync)
        let retry = UUID()
        scheduledRetry = retry
        stateQueue.asyncAfter(deadline: .now() + retryIn) {
            // Called off by `clear()` (the backup was turned off) or replaced by a sync that started since –
            // it would run a second chain of operations next to that one
            guard self.scheduledRetry == retry else {
                Log("CloudKit - Scheduled sync was called off", module: .cloudSync)
                return
            }
            Log("CloudKit - Scheduled sync -> syncing", module: .cloudSync)
            self.startSync()
        }
    }
}

private struct DeletedItem {
    let record: CKRecord.ID
    let type: CKRecord.RecordType
}
