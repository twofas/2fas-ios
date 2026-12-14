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
@testable import Data

final class AutoFillCodeGeneratorTests: XCTestCase {
    private let secret = "VQ6WL2PLUD5FI"
    private let t0 = Date(timeIntervalSince1970: 1_699_999_920) // multiple of 10, 30, 60 and 90
    
    private func service(
        secret: String? = nil,
        period: Period = .period30,
        digits: Digits = .digits6,
        tokenType: TokenType = .totp
    ) -> AutoFillService {
        AutoFillService(
            secret: secret ?? self.secret,
            name: "Name",
            account: nil,
            issuer: nil,
            serviceTypeID: nil,
            iconType: .brand,
            iconTypeID: IconTypeID(),
            labelTitle: "NA",
            labelColor: .default,
            period: period,
            digits: digits,
            algorithm: .SHA1,
            tokenType: tokenType
        )
    }
    
    func testCodeDateKeepsNowWhenMoreThanSixSecondsLeft() {
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0 + 23, period: 30), t0 + 23)
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0, period: 30), t0)
    }
    
    func testCodeDateMovesToNextPeriodWhenSixSecondsOrLessLeft() {
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0 + 24, period: 30), t0 + 30)
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0 + 29.9, period: 30), t0 + 30)
    }
    
    func testCodeDateForOtherPeriods() {
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0 + 54, period: 60), t0 + 60)
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0 + 80, period: 90), t0 + 80)
    }
    
    func testCodeDateBoundariesForLongerPeriods() {
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0 + 53, period: 60), t0 + 53)
        XCTAssertEqual(AutoFillCodeGenerator.codeDate(now: t0 + 84, period: 90), t0 + 90)
    }
    
    func testSteamCodeMatchesTokenGeneratorForCurrentAndNextPeriod() {
        let steam = service(digits: .digits5, tokenType: .steam)
        func expected(_ time: Date) -> String {
            TokenGenerator.generateTOTP(
                secret: secret, time: time, period: .period30, digits: .digits5, algoritm: .SHA1, tokenType: .steam
            )
        }
        XCTAssertEqual(AutoFillCodeGenerator.code(for: steam, now: t0 + 10), expected(t0 + 10))
        XCTAssertEqual(AutoFillCodeGenerator.code(for: steam, now: t0 + 25), expected(t0 + 30))
    }
    
    func testCodeMatchesTokenGeneratorForCurrentAndNextPeriod() {
        let current = AutoFillCodeGenerator.code(for: service(), now: t0 + 10)
        XCTAssertEqual(
            current,
            TokenGenerator.generateTOTP(
                secret: secret, time: t0 + 10, period: .period30, digits: .digits6, algoritm: .SHA1, tokenType: .totp
            )
        )
        let next = AutoFillCodeGenerator.code(for: service(), now: t0 + 25)
        XCTAssertEqual(
            next,
            TokenGenerator.generateTOTP(
                secret: secret, time: t0 + 30, period: .period30, digits: .digits6, algoritm: .SHA1, tokenType: .totp
            )
        )
        XCTAssertFalse(current.isEmpty)
    }
    
    func testSteamCodeIsFiveAlphanumericCharacters() {
        let code = AutoFillCodeGenerator.code(for: service(digits: .digits5, tokenType: .steam), now: t0 + 10)
        XCTAssertEqual(code.count, 5)
        XCTAssertTrue(code.allSatisfy { $0.isLetter || $0.isNumber })
    }
    
    func testCodeHasNoSeparators() {
        let six = AutoFillCodeGenerator.code(for: service(digits: .digits6), now: t0 + 10)
        let eight = AutoFillCodeGenerator.code(for: service(digits: .digits8), now: t0 + 10)
        XCTAssertEqual(six.count, 6)
        XCTAssertEqual(eight.count, 8)
        XCTAssertFalse(six.contains(" "))
        XCTAssertFalse(eight.contains(" "))
    }
}
