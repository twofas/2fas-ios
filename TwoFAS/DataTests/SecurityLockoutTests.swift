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
@testable import Data
@testable import Protection

final class SecurityLockoutTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var storage: AppLockStorageFake!
    private var appLock: AppLockStateInteractor!
    private var security: Security!

    override func setUp() {
        super.setUp()
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        storage = AppLockStorageFake()
        launch()
    }

    override func tearDown() {
        security = nil
        appLock = nil
        storage = nil
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    /// A fresh `Security` over what's kept between launches – as after the app was killed
    private func launch() {
        let protectionStorage = LocalEncryptedStorage(defaults: defaults)
        appLock = AppLockStateInteractor(mainRepository: storage)
        security = Security(
            biometric: BiometricAuth(storage: protectionStorage),
            codeStorage: CodeStorage(storage: protectionStorage)
        )
        security.interactor = appLock
    }

    private func endLockout() {
        storage.lockAppUntil = Date(timeIntervalSinceNow: -1)
    }

    /// Going to the Home Screen and back between wrong PINs must not give the attempts back
    func testReturningFromBackgroundKeepsFailedAttempts() {
        security.authFailed()
        security.authFailed()

        security.applicationDidEnterBackground()
        security.applicationWillEnterForeground()
        security.applicationDidBecomeActive()

        security.authFailed()
        XCTAssertEqual(storage.lockCount, 1)
        XCTAssertTrue(appLock.isAppLocked)
    }

    func testFailedAttemptsSurviveRelaunch() {
        security.authFailed()
        security.authFailed()

        launch()

        security.authFailed()
        XCTAssertEqual(storage.lockCount, 1)
    }

    func testSuccessfulUnlockClearsFailedAttempts() {
        security.authFailed()
        security.authFailed()
        security.authSuccessfully()

        security.authFailed()
        security.authFailed()
        XCTAssertEqual(storage.lockCount, 0)

        security.authFailed()
        XCTAssertEqual(storage.lockCount, 1)
    }

    func testFullSetOfAttemptsAfterLockoutEnds() {
        security.authFailed()
        security.authFailed()
        security.authFailed()
        XCTAssertEqual(storage.lockCount, 1)

        endLockout()
        XCTAssertFalse(appLock.isAppLocked)
        security.applicationDidEnterBackground()
        security.applicationWillEnterForeground()

        security.authFailed()
        security.authFailed()
        XCTAssertEqual(storage.lockCount, 1)

        security.authFailed()
        XCTAssertEqual(storage.lockCount, 2)
    }

    func testNoLimitNeverLocks() {
        storage.appLockAttempts = .noLimit
        for _ in 0..<20 {
            security.authFailed()
        }
        XCTAssertEqual(storage.lockCount, 0)
    }

    /// The PIN checks in Settings count the wrong PINs together with the lock screen
    func testWrongPINsCountTogetherWhereverEntered() {
        security.authFailed()
        XCTAssertFalse(appLock.registerFailedPINAttempt())

        XCTAssertTrue(appLock.registerFailedPINAttempt())
        XCTAssertEqual(storage.lockCount, 1)
        XCTAssertFalse(security.canAuthorize)
    }

    func testSuccessInSettingsClearsFailedAttempts() {
        security.authFailed()
        security.authFailed()
        appLock.clearFailedPINAttempts()

        security.authFailed()
        security.authFailed()
        XCTAssertEqual(storage.lockCount, 0)
    }
}

private final class AppLockStorageFake: AppLockStateStoring {
    var appLockAttempts: AppLockAttempts? = .try3
    var appLockBlockTime: AppLockBlockTime? = .min3
    var lockAppUntil: Date?
    private(set) var failedPINAttempts = 0
    private(set) var lockCount = 0

    func setAppLockAttempts(_ value: AppLockAttempts) {
        appLockAttempts = value
    }

    func setAppLockBlockTime(_ value: AppLockBlockTime) {
        appLockBlockTime = value
    }

    func setLockAppUntil(date: Date) {
        lockCount += 1
        lockAppUntil = date
    }

    func clearLockAppUntil() {
        lockAppUntil = nil
    }

    func setFailedPINAttempts(_ value: Int) {
        failedPINAttempts = value
    }

    func biometryAuthenticationStarted() {}
    func biometryAuthenticationEnded() {}
}
