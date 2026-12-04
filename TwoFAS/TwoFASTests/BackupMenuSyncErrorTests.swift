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

final class BackupMenuSyncErrorTests: XCTestCase {
    private var interactor: BackupMenuInteractorFake!
    private var flowController: BackupMenuFlowFake!
    private var presenter: BackupMenuPresenter!

    override func setUp() {
        super.setUp()
        interactor = BackupMenuInteractorFake()
        flowController = BackupMenuFlowFake()
        presenter = BackupMenuPresenter(flowController: flowController, interactor: interactor)
        presenter.syncErrorHideDelay = 0.2
    }

    override func tearDown() {
        presenter = nil
        flowController = nil
        interactor = nil
        super.tearDown()
    }

    private func announce(_ error: CloudState.NotAvailableReason?) {
        interactor.syncError = error
        NotificationCenter.default.post(name: .syncErrorDidChange, object: nil)
    }

    private func wait(_ time: TimeInterval) {
        let passed = expectation(description: "time passed")
        DispatchQueue.main.asyncAfter(deadline: .now() + time) { passed.fulfill() }
        wait(for: [passed], timeout: time + 5)
    }

    func testFrameShowsTheKeptErrorWhenTheScreenAppears() {
        interactor.syncError = .newerVersion
        presenter.viewWillAppear()
        XCTAssertEqual(presenter.syncErrorMessage, CloudState.NotAvailableReason.newerVersion.description)
    }

    func testFrameDisappearsAfterANewSyncStarted() {
        interactor.syncError = .newerVersion
        presenter.viewWillAppear()

        announce(nil)
        XCTAssertNotNil(presenter.syncErrorMessage, "Not at once – the next error may be on its way")
        wait(0.4)
        XCTAssertNil(presenter.syncErrorMessage)
    }

    func testErrorRightAfterTheSyncStartedOnlyChangesWhatTheFrameSays() {
        interactor.syncError = .newerVersion
        presenter.viewWillAppear()

        announce(nil)
        announce(.useriCloudProblem)
        XCTAssertEqual(presenter.syncErrorMessage, CloudState.NotAvailableReason.useriCloudProblem.description)
        wait(0.4)
        XCTAssertEqual(
            presenter.syncErrorMessage,
            CloudState.NotAvailableReason.useriCloudProblem.description,
            "The hiding that was waiting was called off"
        )
    }

    func testClosingTheFrameForgetsTheError() {
        interactor.syncError = .overQuota
        presenter.viewWillAppear()

        presenter.handleDismissSyncError()
        XCTAssertNil(presenter.syncErrorMessage)
        XCTAssertEqual(interactor.clearedSyncErrors, 1)
        XCTAssertNil(interactor.syncError)
    }
}

private final class BackupMenuFlowFake: BackupMenuFlowControlling {
    func toFileImport() {}
    func toFileExport() {}
    func toManageAppleWatch() {}
    func toManageBackup() {}
    func toAdvanced() {}
}

private final class BackupMenuInteractorFake: BackupMenuModuleInteracting {
    var syncError: CloudState.NotAvailableReason?
    private(set) var clearedSyncErrors = 0

    func clearSyncError() {
        clearedSyncErrors += 1
        syncError = nil
        NotificationCenter.default.post(name: .syncErrorDidChange, object: nil)
    }

    var isBackupAllowed = true
    var isBackupOn = false
    var exportEnabled = false
    var isBackupAvailable = true
    var isCloudBackupConnected = false
    var isCloudBackupSynced = false
    var isCloudBackupSyncing = false
    var reload: Callback?
    var iCloudState: CloudState = .disabledAvailable
    var encryptionTypeIsUser = false
    var backupEncryption: CloudEncryptionType?
    var syncSuccessDate: Date?
    var openBackupExportOnAppear = false

    func startMonitoring() {}
    func stopMonitoring() {}
    func erase(completion: @escaping ResultCallback) {}
    func toggleBackup() {}
    func reloadKeys() {}
    func disableAndForgetAll() {}
    func setOpenBackupExportOnAppear(_ value: Bool) {}
}
