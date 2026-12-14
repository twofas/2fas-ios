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

final class AutoFillMDMRulesTests: XCTestCase {
    private var storage: AutoFillStoringFake!
    private var autoFill: AutoFillInteractingFake!
    private var rules: AutoFillMDMRules!

    override func setUp() {
        super.setUp()
        storage = AutoFillStoringFake()
        autoFill = AutoFillInteractingFake()
        rules = AutoFillMDMRules(storage: storage, autoFillInteractor: autoFill)
    }

    override func tearDown() {
        rules = nil
        autoFill = nil
        storage = nil
        super.tearDown()
    }

    func testApplyMirrorsBlockedIntoExtensionStorage() {
        storage.mdmIsAutoFillBlocked = true

        rules.apply()

        XCTAssertTrue(storage.isAutoFillBlocked)
    }

    func testApplyMirrorsUnblockedIntoExtensionStorage() {
        storage.isAutoFillBlocked = true
        storage.mdmIsAutoFillBlocked = false

        rules.apply()

        XCTAssertFalse(storage.isAutoFillBlocked)
    }

    func testApplyReconcilesOnlyWhenBlockedStateChanges() {
        rules.apply()
        XCTAssertEqual(autoFill.reconcileCount, 0)

        storage.mdmIsAutoFillBlocked = true
        rules.apply()
        XCTAssertEqual(autoFill.reconcileCount, 1)

        rules.apply()
        XCTAssertEqual(autoFill.reconcileCount, 1)

        storage.mdmIsAutoFillBlocked = false
        rules.apply()
        XCTAssertEqual(autoFill.reconcileCount, 2)
    }

    func testApplyResetsBypassWhenPasscodeRequired() {
        storage.isAutoFillPINBypassEnabled = true
        storage.mdmIsPasscodeRequried = true

        rules.apply()

        XCTAssertFalse(storage.isAutoFillPINBypassEnabled)
    }

    func testApplyKeepsBypassWhenPasscodeNotRequired() {
        storage.isAutoFillPINBypassEnabled = true
        storage.mdmIsPasscodeRequried = false

        rules.apply()

        XCTAssertTrue(storage.isAutoFillPINBypassEnabled)
    }
}
