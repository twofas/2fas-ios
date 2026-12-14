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

final class AutoFillSecurityTests: XCTestCase {
    private let pin = "1234"
    private let wrongPIN = "0000"

    private var protectionSuiteName: String!
    private var sharedSuiteName: String!
    private var protectionDefaults: UserDefaults!
    private var sharedDefaults: UserDefaults!
    private var storage: AppLockSharedStorage!
    private var security: AutoFillSecurity!

    override func setUp() {
        super.setUp()
        protectionSuiteName = "test.\(UUID().uuidString)"
        sharedSuiteName = "test.\(UUID().uuidString)"
        protectionDefaults = UserDefaults(suiteName: protectionSuiteName)
        sharedDefaults = UserDefaults(suiteName: sharedSuiteName)

        let protectionStorage = LocalEncryptedStorage(defaults: protectionDefaults)
        let codeStorage = CodeStorage(storage: protectionStorage)
        codeStorage.save(PINValue: pin, codeType: .PIN4)

        storage = AppLockSharedStorage(shared: sharedDefaults, legacy: nil)
        storage.setAppLockAttempts(.try3)
        storage.setAppLockBlockTime(.min3)

        security = AutoFillSecurity(
            codeStorage: codeStorage,
            biometricAuth: BiometricAuth(storage: protectionStorage),
            storage: storage
        )
    }

    override func tearDown() {
        security = nil
        storage = nil
        protectionDefaults.removePersistentDomain(forName: protectionSuiteName)
        sharedDefaults.removePersistentDomain(forName: sharedSuiteName)
        protectionDefaults = nil
        sharedDefaults = nil
        super.tearDown()
    }

    func testReadsPINSettings() {
        XCTAssertTrue(security.isPINSet)
        XCTAssertEqual(security.codeLength, 4)
        XCTAssertFalse(security.isLockedOut)
        XCTAssertEqual(security.secondsTillUnlock, 0)
    }

    func testWrongPINCountsTowardsSharedLockout() {
        XCTAssertFalse(security.verifyPIN(wrongPIN))
        XCTAssertFalse(security.verifyPIN(wrongPIN))
        XCTAssertFalse(security.isLockedOut)
        XCTAssertFalse(security.verifyPIN(wrongPIN))

        XCTAssertTrue(security.isLockedOut)
        XCTAssertGreaterThan(security.secondsTillUnlock, 0)

        // The app sees the same lockout
        let appInteractor = AppLockStateInteractor(
            mainRepository: AppLockSharedStorage(shared: sharedDefaults, legacy: nil)
        )
        XCTAssertTrue(appInteractor.isAppLocked)
    }

    func testCorrectPINClearsFailedAttempts() {
        XCTAssertFalse(security.verifyPIN(wrongPIN))
        XCTAssertFalse(security.verifyPIN(wrongPIN))
        XCTAssertEqual(storage.failedPINAttempts, 2)

        XCTAssertTrue(security.verifyPIN(pin))
        XCTAssertEqual(storage.failedPINAttempts, 0)
    }

    func testCorrectPINDuringLockoutIsRejected() {
        for _ in 0..<3 {
            XCTAssertFalse(security.verifyPIN(wrongPIN))
        }
        XCTAssertTrue(security.isLockedOut)

        XCTAssertFalse(security.verifyPIN(pin))
        XCTAssertTrue(security.isLockedOut)
    }

    func testLockoutStartedElsewhereIsVisible() {
        storage.setLockAppUntil(date: Date(timeIntervalSinceNow: 60))

        XCTAssertTrue(security.isLockedOut)
        XCTAssertGreaterThan(security.secondsTillUnlock, 0)
    }

    func testNoBiometryWhenNotEnabled() throws {
        XCTAssertEqual(security.biometryType, .none)

        var result: Bool?
        security.authenticateUsingBiometry(reason: "Reason") { result = $0 }
        XCTAssertFalse(try XCTUnwrap(result))
    }

    func testBiometryRefusedDuringLockout() throws {
        storage.setLockAppUntil(date: Date(timeIntervalSinceNow: 60))

        var result: Bool?
        security.authenticateUsingBiometry(reason: "Reason") { result = $0 }
        XCTAssertFalse(try XCTUnwrap(result))
        XCTAssertEqual(security.biometryType, .none)
    }

    func testBiometrySuccessClearsFailedAttempts() {
        XCTAssertFalse(security.verifyPIN(wrongPIN))
        security.biometrySucceeded()
        XCTAssertEqual(storage.failedPINAttempts, 0)
    }
}
