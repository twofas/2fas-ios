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
@testable import Common

final class DeviceNameRulesTests: XCTestCase {
    func testNameWithinLimitIsLeftUntouched() {
        let name = "iPhone 16 Pro Max (iPhone)"
        XCTAssertFalse(ServiceRules.isDeviceNameTooLong(name))
        XCTAssertEqual(ServiceRules.limitedDeviceName(name), name)
    }
    
    func testNameRejectedByServerIsShortened() {
        let name = "iPhone SE (2nd generation) (iPhone)"
        XCTAssertTrue(ServiceRules.isDeviceNameTooLong(name))
        let limited = ServiceRules.limitedDeviceName(name)
        XCTAssertEqual(limited, "iPhone SE (2nd generation) (iPho")
        XCTAssertEqual(limited.unicodeScalars.count, ServiceRules.deviceNameMaxLength)
    }
    
    func testLimitCountsUnicodeCodePointsLikeTheServer() {
        // Each family emoji is a single character made of 7 code points
        let name = String(repeating: "👨‍👩‍👧‍👦", count: 5)
        XCTAssertEqual(name.count, 5)
        XCTAssertTrue(ServiceRules.isDeviceNameTooLong(name))
        let limited = ServiceRules.limitedDeviceName(name)
        XCTAssertEqual(limited.count, 4)
        XCTAssertLessThanOrEqual(limited.unicodeScalars.count, ServiceRules.deviceNameMaxLength)
    }
    
    func testTrailingSpaceLeftAfterShorteningIsRemoved() {
        let name = String(repeating: "a", count: 31) + " bcd"
        XCTAssertEqual(ServiceRules.limitedDeviceName(name), String(repeating: "a", count: 31))
    }
}
