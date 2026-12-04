//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2026 Two Factor Authentication Service, Inc.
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

protocol SyncErrorStoring: AnyObject {
    var syncError: [String: String]? { get }
    func saveSyncError(_ error: [String: String]?)
    var wasSyncOn: Bool { get }
    func setWasSyncOn(_ value: Bool)
}

extension UserDefaultsRepositoryImpl: SyncErrorStoring {}

/// Remembers the error that ended the backup. It's kept – also over a restart of the app – until the next sync
/// starts (the user turns the backup on again) or the user dismisses it.
///
/// Only an error that ended a backup that was on is kept. iCloud that isn't available on a device where the
/// backup was never turned on is reported the same way with every start of the app, and is no error to show.
final class SyncErrorRecorder {
    private let storage: SyncErrorStoring
    private let notificationCenter: NotificationCenter
    
    init(storage: SyncErrorStoring, notificationCenter: NotificationCenter = .default) {
        self.storage = storage
        self.notificationCenter = notificationCenter
    }
    
    var current: CloudState.NotAvailableReason? {
        storage.syncError.flatMap { CloudState.NotAvailableReason(storedSyncError: $0) }
    }
    
    func stateChanged(_ state: CloudState) {
        switch state {
        case .enabled(let sync):
            storage.setWasSyncOn(true)
            if sync == .syncing {
                save(nil)
            }
        case .disabledNotAvailable(let reason):
            guard storage.wasSyncOn else { return }
            storage.setWasSyncOn(false)
            // iCloud turned off by the user in the system settings is their decision, not an error
            if reason != .disabledByUser {
                save(reason)
            }
        case .disabledAvailable:
            storage.setWasSyncOn(false)
        case .unknown:
            break
        }
    }
    
    /// The user turns the backup on: what stopped it the last time doesn't apply any more – and when it can't
    /// be turned on, the reason is an error of this try, even if the backup never got to start
    func backupTurnOnRequested() {
        storage.setWasSyncOn(true)
        save(nil)
    }
    
    func dismiss() {
        save(nil)
    }
    
    private func save(_ reason: CloudState.NotAvailableReason?) {
        let stored = reason?.storedSyncError
        guard stored != storage.syncError else { return }
        storage.saveSyncError(stored)
        if Thread.isMainThread {
            notificationCenter.post(name: .syncErrorDidChange, object: nil)
        } else {
            DispatchQueue.main.async { [notificationCenter] in
                notificationCenter.post(name: .syncErrorDidChange, object: nil)
            }
        }
    }
}

extension CloudState.NotAvailableReason {
    private enum StoredKey {
        static let kind = "kind"
        static let detail = "detail"
        static let domain = "domain"
        static let code = "code"
    }
    
    /// What is saved in the user defaults. The texts shown to the user aren't – they're made from it again, in
    /// the language the app uses then.
    var storedSyncError: [String: String] {
        switch self {
        case .overQuota: return [StoredKey.kind: "overQuota"]
        case .disabledByUser: return [StoredKey.kind: "disabledByUser"]
        case .useriCloudProblem: return [StoredKey.kind: "useriCloudProblem"]
        case .other: return [StoredKey.kind: "other"]
        case .newerVersion: return [StoredKey.kind: "newerVersion"]
        case .cloudEncryptedUser: return [StoredKey.kind: "cloudEncryptedUser"]
        case .cloudEncryptedSystem: return [StoredKey.kind: "cloudEncryptedSystem"]
        case .incorrectService(let serviceName):
            return [StoredKey.kind: "incorrectService", StoredKey.detail: serviceName]
        case .error(let error):
            var stored = [StoredKey.kind: "error"]
            if let error {
                stored[StoredKey.detail] = error.localizedDescription
                stored[StoredKey.domain] = error.domain
                stored[StoredKey.code] = String(error.code)
            }
            return stored
        case .encryptionError(let encryptionError):
            let detail = switch encryptionError {
            case .cantCreateEncryptionElements: "cantCreateEncryptionElements"
            case .missingSystemKey: "missingSystemKey"
            case .missingUserKey: "missingUserKey"
            case .missingAllKeys: "missingAllKeys"
            case .unreadableRecords: "unreadableRecords"
            }
            return [StoredKey.kind: "encryptionError", StoredKey.detail: detail]
        }
    }
    
    init?(storedSyncError stored: [String: String]) {
        let detail = stored[StoredKey.detail]
        switch stored[StoredKey.kind] {
        case "overQuota": self = .overQuota
        case "disabledByUser": self = .disabledByUser
        case "useriCloudProblem": self = .useriCloudProblem
        case "other": self = .other
        case "newerVersion": self = .newerVersion
        case "cloudEncryptedUser": self = .cloudEncryptedUser
        case "cloudEncryptedSystem": self = .cloudEncryptedSystem
        case "incorrectService": self = .incorrectService(serviceName: detail ?? "")
        case "error":
            guard let detail, let domain = stored[StoredKey.domain], let code = stored[StoredKey.code].flatMap(Int.init)
            else {
                self = .error(error: nil)
                return
            }
            self = .error(error: NSError(domain: domain, code: code, userInfo: [NSLocalizedDescriptionKey: detail]))
        case "encryptionError":
            switch detail {
            case "cantCreateEncryptionElements": self = .encryptionError(encryptionError: .cantCreateEncryptionElements)
            case "missingSystemKey": self = .encryptionError(encryptionError: .missingSystemKey)
            case "missingUserKey": self = .encryptionError(encryptionError: .missingUserKey)
            case "missingAllKeys": self = .encryptionError(encryptionError: .missingAllKeys)
            case "unreadableRecords": self = .encryptionError(encryptionError: .unreadableRecords)
            default: return nil
            }
        default: return nil
        }
    }
}
