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

final class AppLockSharedStorageTests: XCTestCase {
    private let keys = ["appLockAttempts", "appLockBlockTime", "lockAppUntil", "failedPINAttempts", "sortType"]

    private var sharedSuiteName: String!
    private var legacySuiteName: String!
    private var shared: UserDefaults!
    private var legacy: UserDefaults!

    override func setUp() {
        super.setUp()
        sharedSuiteName = "test.\(UUID().uuidString)"
        legacySuiteName = "test.\(UUID().uuidString)"
        shared = UserDefaults(suiteName: sharedSuiteName)
        legacy = UserDefaults(suiteName: legacySuiteName)
    }

    override func tearDown() {
        shared.removePersistentDomain(forName: sharedSuiteName)
        legacy.removePersistentDomain(forName: legacySuiteName)
        shared = nil
        legacy = nil
        super.tearDown()
    }

    func testMigratesLegacyValuesOnce() {
        let lockDate = Date(timeIntervalSince1970: 1_900_000_000)
        legacy.set(AppLockAttempts.try5.rawValue, forKey: "appLockAttempts")
        legacy.set(AppLockBlockTime.min3.rawValue, forKey: "appLockBlockTime")
        legacy.set(2, forKey: "failedPINAttempts")
        legacy.set(lockDate.timeIntervalSince1970, forKey: "lockAppUntil")
        legacy.set("az", forKey: "sortType")

        let storage = AppLockSharedStorage(shared: shared, legacy: legacy)

        XCTAssertEqual(shared.string(forKey: "appLockAttempts"), AppLockAttempts.try5.rawValue)
        XCTAssertEqual(shared.string(forKey: "appLockBlockTime"), AppLockBlockTime.min3.rawValue)
        XCTAssertEqual(shared.integer(forKey: "failedPINAttempts"), 2)
        XCTAssertEqual(shared.double(forKey: "lockAppUntil"), lockDate.timeIntervalSince1970)
        XCTAssertEqual(shared.string(forKey: "sortType"), "az")
        for key in keys {
            XCTAssertNil(legacy.object(forKey: key), key)
        }

        XCTAssertEqual(storage.appLockAttempts, .try5)
        XCTAssertEqual(storage.appLockBlockTime, .min3)
        XCTAssertEqual(storage.failedPINAttempts, 2)
        XCTAssertEqual(storage.lockAppUntil, lockDate)
        XCTAssertEqual(storage.sortType, .az)

        // A later launch finds nothing left to move and keeps what's shared
        storage.setFailedPINAttempts(1)
        let relaunched = AppLockSharedStorage(shared: shared, legacy: legacy)
        XCTAssertEqual(relaunched.failedPINAttempts, 1)
    }

    func testDoesNotOverwriteSharedValues() {
        shared.set(1, forKey: "failedPINAttempts")
        legacy.set(4, forKey: "failedPINAttempts")

        let storage = AppLockSharedStorage(shared: shared, legacy: legacy)

        XCTAssertEqual(storage.failedPINAttempts, 1)
        XCTAssertNil(legacy.object(forKey: "failedPINAttempts"))
    }

    func testTwoInstancesShareState() {
        let lockDate = Date(timeIntervalSince1970: 1_900_000_000)
        let first = AppLockSharedStorage(shared: shared, legacy: nil)
        let second = AppLockSharedStorage(shared: shared, legacy: nil)

        first.setFailedPINAttempts(2)
        first.setLockAppUntil(date: lockDate)
        first.setSortType(.za)

        XCTAssertEqual(second.failedPINAttempts, 2)
        XCTAssertEqual(second.lockAppUntil, lockDate)
        XCTAssertEqual(second.sortType, .za)

        second.clearLockAppUntil()
        XCTAssertNil(first.lockAppUntil)
    }
}
