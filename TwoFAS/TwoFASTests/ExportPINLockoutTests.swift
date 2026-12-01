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

import XCTest
import Common
import Data
@testable import TwoFAS

/// The PIN screens in front of an export count wrong PINs toward the app lockout, like the lock screen does
final class ExportPINLockoutTests: XCTestCase {
    private let correctPIN = [1, 2, 3, 4]
    private let wrongPIN = [9, 9, 9, 9]

    private var appLock: AppLockFake!
    private var timer: TimerFake!
    private var protection: ProtectionFake!

    override func setUp() {
        super.setUp()
        appLock = AppLockFake()
        timer = TimerFake()
        protection = ProtectionFake(correctPIN: correctPIN)
    }

    override func tearDown() {
        appLock = nil
        timer = nil
        protection = nil
        super.tearDown()
    }

    // MARK: - Transfer (QR code export)

    func testTransferLocksAfterTheLastAllowedAttempt() {
        let flow = TransferFlowSpy()
        let presenter = makeTransferPresenter(flow: flow)

        enter(wrongPIN, into: presenter)
        enter(wrongPIN, into: presenter)
        XCTAssertFalse(presenter.isInputDisabled)
        XCTAssertEqual(presenter.info, T.Security.incorrectPIN)

        enter(wrongPIN, into: presenter)
        XCTAssertTrue(presenter.isInputDisabled)
        XCTAssertEqual(presenter.info, T.Security.tooManyAttemptsTryAgainAfter("3"))
        XCTAssertTrue(timer.isRunning)
        XCTAssertEqual(flow.successCount, 0)
    }

    func testTransferIgnoresKeysWhileLocked() {
        appLock.lock()
        let presenter = makeTransferPresenter(flow: TransferFlowSpy())
        presenter.viewWillAppear()

        enter(correctPIN, into: presenter)

        XCTAssertEqual(presenter.enteredDigitCount, 0)
        XCTAssertTrue(presenter.isInputDisabled)
    }

    func testTransferOpenedDuringLockoutUnlocksWhenItEnds() {
        appLock.lock()
        let presenter = makeTransferPresenter(flow: TransferFlowSpy())
        presenter.viewWillAppear()
        XCTAssertTrue(presenter.isInputDisabled)
        XCTAssertEqual(presenter.info, T.Security.tooManyAttemptsTryAgainAfter("3"))
        XCTAssertTrue(timer.isRunning)

        appLock.endLockout()
        timer.tick()

        XCTAssertFalse(presenter.isInputDisabled)
        XCTAssertEqual(presenter.info, T.Security.enterCurrentPin)
        XCTAssertFalse(timer.isRunning)
    }

    func testTransferCorrectPINClearsFailedAttempts() {
        let flow = TransferFlowSpy()
        let presenter = makeTransferPresenter(flow: flow)

        enter(wrongPIN, into: presenter)
        enter(wrongPIN, into: presenter)
        enter(correctPIN, into: presenter)

        XCTAssertEqual(flow.successCount, 1)
        XCTAssertEqual(appLock.failedAttempts, 0)
    }

    // MARK: - Backup file export

    func testBackupExportLocksAfterTheLastAllowedAttempt() {
        let flow = ExporterFlowSpy()
        let presenter = makeExporterPresenter(flow: flow)

        enter(wrongPIN, into: presenter)
        enter(wrongPIN, into: presenter)
        XCTAssertFalse(presenter.isInputDisabled)

        enter(wrongPIN, into: presenter)
        XCTAssertTrue(presenter.isInputDisabled)
        XCTAssertEqual(presenter.info, T.Security.tooManyAttemptsTryAgainAfter("3"))
        XCTAssertTrue(timer.isRunning)
        XCTAssertEqual(flow.exportCount, 0)
    }

    func testBackupExportIgnoresKeysWhileLocked() {
        appLock.lock()
        let flow = ExporterFlowSpy()
        let presenter = makeExporterPresenter(flow: flow)
        presenter.viewWillAppear()

        enter(correctPIN, into: presenter)

        XCTAssertEqual(presenter.enteredDigitCount, 0)
        XCTAssertEqual(flow.exportCount, 0)
    }

    func testBackupExportOpenedDuringLockoutUnlocksWhenItEnds() {
        appLock.lock()
        let presenter = makeExporterPresenter(flow: ExporterFlowSpy())
        presenter.viewWillAppear()
        XCTAssertTrue(presenter.isInputDisabled)
        XCTAssertTrue(timer.isRunning)

        appLock.endLockout()
        timer.tick()

        XCTAssertFalse(presenter.isInputDisabled)
        XCTAssertEqual(presenter.info, T.Security.enterCurrentPin)
    }

    func testBackupExportCorrectPINClearsFailedAttempts() {
        let flow = ExporterFlowSpy()
        let presenter = makeExporterPresenter(flow: flow)

        enter(wrongPIN, into: presenter)
        enter(wrongPIN, into: presenter)
        enter(correctPIN, into: presenter)

        XCTAssertEqual(flow.exportCount, 1)
        XCTAssertEqual(appLock.failedAttempts, 0)
    }

    // MARK: - Helpers

    private func makeTransferPresenter(flow: TransferFlowSpy) -> ExportQuestionPINVerificationPresenter {
        let interactor = ExportQuestionPINVerificationModuleInteractor(
            protectionInteractor: protection,
            timerInteractor: timer,
            appLockStateInteractor: appLock
        )
        return ExportQuestionPINVerificationPresenter(flowController: flow, interactor: interactor)
    }

    private func makeExporterPresenter(flow: ExporterFlowSpy) -> ExporterPINPresenter {
        let interactor = ExporterPINModuleInteractor(
            protectionInteractor: protection,
            exportToFileInteractor: ExportToFileFake(),
            timerInteractor: timer,
            appLockStateInteractor: appLock
        )
        return ExporterPINPresenter(flowController: flow, interactor: interactor, password: nil)
    }

    /// Types the digits and waits for the presenter to take the full PIN
    private func enter(_ digits: [Int], into presenter: some PINEntryPresenting) {
        digits.forEach { presenter.onKeyPressed(.digit($0)) }
        let gathered = expectation(description: "PIN gathered")
        DispatchQueue.main.asyncAfter(deadline: .now() + PINDotsAnimation.fillDuration + 0.05) {
            gathered.fulfill()
        }
        wait(for: [gathered], timeout: 2)
    }
}

// MARK: - Fakes

/// Three attempts, three minutes – the defaults
private final class AppLockFake: AppLockStateInteracting {
    private(set) var failedAttempts = 0
    private var lockedUntil: Date?

    var isAppLocked: Bool {
        guard let lockedUntil else { return false }
        return lockedUntil > Date()
    }

    var appLockAttempts: AppLockAttempts = .try3
    func setAppLockAttempts(_ value: AppLockAttempts) { appLockAttempts = value }
    var appLockBlockTime: AppLockBlockTime = .min3
    func setAppLockBlockTime(_ value: AppLockBlockTime) { appLockBlockTime = value }

    var appLockRemainingSeconds: Int? { isAppLocked ? 180 : nil }

    func lockApp() { lock() }

    func registerFailedPINAttempt() -> Bool {
        failedAttempts += 1
        guard failedAttempts >= appLockAttempts.value else { return false }
        failedAttempts = 0
        lock()
        return true
    }

    func clearFailedPINAttempts() { failedAttempts = 0 }

    func biometryAuthenticationStarted() {}
    func biometryAuthenticationEnded() {}

    func lock() { lockedUntil = Date().addingTimeInterval(180) }
    func endLockout() { lockedUntil = nil }
}

private final class TimerFake: TimerInteracting {
    var timerTicked: Callback?
    private(set) var isRunning = false

    func destroy() { isRunning = false }
    func pause() { isRunning = false }
    func start() { isRunning = true }

    func tick() {
        guard isRunning else { return }
        timerTicked?()
    }
}

private final class ProtectionFake: ProtectionInteracting {
    private let correctPIN: [Int]

    init(correctPIN: [Int]) {
        self.correctPIN = correctPIN
    }

    var isPINSet: Bool { true }
    var isBiometryEnabled: Bool { false }
    var isBiometryAvailable: Bool { false }
    var pinType: PINType? { .digits4 }
    var currentCodeLength: Int { correctPIN.count }
    var biometryType: BiometryType { .none }

    func disableBiometry() {}
    func enableBiometry() {}
    func setPINOff() {}
    func savePIN(_ PIN: String, typeOfPIN: PINType) {}
    func validatePIN(_ PIN: String) -> Bool { PIN == correctPIN.map(String.init).joined() }
    func isPINCorrect(_ PIN: [Int]) -> Bool { PIN == correctPIN }
}

private final class ExportToFileFake: ExportToFileInteracting {
    func export(with password: String?, completion: @escaping (URL?) -> Void) {
        completion(URL(fileURLWithPath: "/tmp/backup.2fas"))
    }
}

private final class TransferFlowSpy: ExportQuestionPINVerificationFlowControlling {
    private(set) var successCount = 0

    func toClose() {}
    func toSuccess() { successCount += 1 }
}

private final class ExporterFlowSpy: ExporterPINFlowControlling {
    private(set) var exportCount = 0

    func toClose() {}
    func toExport(with url: URL) { exportCount += 1 }
    func toExportError() {}
}
