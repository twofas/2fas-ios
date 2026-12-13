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

import XCTest
import Common
@testable import Data
@testable import TwoFAS

final class SyncErrorRecorderTests: XCTestCase {
    private var storage: SyncErrorStorageFake!
    private var center: NotificationCenter!
    private var recorder: SyncErrorRecorder!
    private var announcements = 0
    private var observer: NSObjectProtocol?

    override func setUp() {
        super.setUp()
        storage = SyncErrorStorageFake()
        center = NotificationCenter()
        recorder = SyncErrorRecorder(storage: storage, notificationCenter: center)
        announcements = 0
        observer = center.addObserver(forName: .syncErrorDidChange, object: nil, queue: nil) { [weak self] _ in
            self?.announcements += 1
        }
    }

    override func tearDown() {
        observer.map(center.removeObserver)
        observer = nil
        recorder = nil
        center = nil
        storage = nil
        super.tearDown()
    }

    func testErrorThatEndsTheBackupIsKeptUntilTheNextSyncStarts() {
        recorder.stateChanged(.enabled(sync: .syncing))
        recorder.stateChanged(.disabledNotAvailable(reason: .encryptionError(encryptionError: .missingSystemKey)))

        XCTAssertEqual(recorder.current, .encryptionError(encryptionError: .missingSystemKey))
        XCTAssertEqual(announcements, 1)

        // Kept by another start of the app
        let restarted = SyncErrorRecorder(storage: storage, notificationCenter: center)
        XCTAssertEqual(restarted.current, .encryptionError(encryptionError: .missingSystemKey))

        restarted.backupTurnOnRequested()
        XCTAssertNil(restarted.current)
        XCTAssertEqual(announcements, 2)
    }

    func testSyncThatStartsClearsTheError() {
        recorder.stateChanged(.enabled(sync: .synced))
        recorder.stateChanged(.disabledNotAvailable(reason: .overQuota))
        XCTAssertEqual(recorder.current, .overQuota)

        recorder.stateChanged(.enabled(sync: .syncing))
        XCTAssertNil(recorder.current)
    }

    func testCloudNotAvailableWithoutABackupThatWasOnIsNoError() {
        recorder.stateChanged(.unknown)
        recorder.stateChanged(.disabledNotAvailable(reason: .other))
        recorder.stateChanged(.disabledNotAvailable(reason: .useriCloudProblem))

        XCTAssertNil(recorder.current)
        XCTAssertEqual(announcements, 0)
    }

    func testErrorRightAfterTurningTheBackupOnIsKept() {
        // No access to iCloud: the backup never gets to "enabled"
        recorder.backupTurnOnRequested()
        recorder.stateChanged(.disabledNotAvailable(reason: .useriCloudProblem))

        XCTAssertEqual(recorder.current, .useriCloudProblem)
    }

    func testDismissedErrorDoesNotComeBackWithTheSameState() {
        recorder.stateChanged(.enabled(sync: .syncing))
        recorder.stateChanged(.disabledNotAvailable(reason: .newerVersion))
        recorder.dismiss()
        XCTAssertNil(recorder.current)

        // Every screen that starts watching the state gets it announced again
        recorder.stateChanged(.disabledNotAvailable(reason: .newerVersion))
        XCTAssertNil(recorder.current)
    }

    func testBackupTurnedOffByTheUserIsNoError() {
        recorder.stateChanged(.enabled(sync: .synced))
        recorder.stateChanged(.disabledAvailable)
        recorder.stateChanged(.disabledNotAvailable(reason: .other))
        XCTAssertNil(recorder.current)

        recorder.stateChanged(.enabled(sync: .synced))
        recorder.stateChanged(.disabledNotAvailable(reason: .disabledByUser))
        XCTAssertNil(recorder.current)
    }

    func testEveryReasonIsReadBackAsItWasSaved() {
        let error = NSError(domain: "CKErrorDomain", code: 4, userInfo: [NSLocalizedDescriptionKey: "No network"])
        let reasons: [CloudState.NotAvailableReason] = [
            .overQuota, .useriCloudProblem, .other, .newerVersion, .cloudEncryptedUser, .cloudEncryptedSystem,
            .incorrectService(serviceName: "Service"), .error(error: error), .error(error: nil),
            .encryptionError(encryptionError: .cantCreateEncryptionElements),
            .encryptionError(encryptionError: .missingSystemKey),
            .encryptionError(encryptionError: .missingUserKey),
            .encryptionError(encryptionError: .missingAllKeys),
            .encryptionError(encryptionError: .unreadableRecords)
        ]
        for reason in reasons {
            let read = CloudState.NotAvailableReason(storedSyncError: reason.storedSyncError)
            XCTAssertEqual(read, reason)
            XCTAssertEqual(read?.description, reason.description)
        }
    }
}

private final class SyncErrorStorageFake: SyncErrorStoring {
    private(set) var syncError: [String: String]?
    private(set) var wasSyncOn = false

    func saveSyncError(_ error: [String: String]?) {
        syncError = error
    }

    func setWasSyncOn(_ value: Bool) {
        wasSyncOn = value
    }
}
