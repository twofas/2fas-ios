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
@testable import Common

final class AutoFillHostTests: XCTestCase {
    func testNormalizesValidInput() {
        XCTAssertEqual(AutoFillHost.normalize("https://www.GitHub.com/login?x=1"), "github.com")
        XCTAssertEqual(AutoFillHost.normalize("github.com"), "github.com")
        XCTAssertEqual(AutoFillHost.normalize("HTTP://user:pw@Login.Example.co.uk:8443/a"), "login.example.co.uk")
        XCTAssertEqual(AutoFillHost.normalize("example.com."), "example.com")
        XCTAssertEqual(AutoFillHost.normalize("  example.com  "), "example.com")
        XCTAssertEqual(AutoFillHost.normalize("192.168.1.10:8080"), "192.168.1.10")
        XCTAssertEqual(AutoFillHost.normalize("xn--bcher-kva.example"), "xn--bcher-kva.example")
        XCTAssertEqual(AutoFillHost.normalize("wwwexample.com"), "wwwexample.com")
    }
    
    func testRejectsInvalidInput() {
        XCTAssertNil(AutoFillHost.normalize(""))
        XCTAssertNil(AutoFillHost.normalize("https://"))
        XCTAssertNil(AutoFillHost.normalize("localhost"))
        XCTAssertNil(AutoFillHost.normalize("not a host"))
    }
    
    func testRejectsCharactersThatCannotAppearInHost() {
        XCTAssertNil(AutoFillHost.normalize("exa mple.com/path"))
        XCTAssertNil(AutoFillHost.normalize("https://exa mple.com"))
        XCTAssertNil(AutoFillHost.normalize("a\\b.com"))
        XCTAssertNil(AutoFillHost.normalize("exa<mple.com"))
        XCTAssertNil(AutoFillHost.normalize("..com"))
        XCTAssertNil(AutoFillHost.normalize(".com"))
        XCTAssertNil(AutoFillHost.normalize("www."))
    }
    
    func testKeepsIDNUnconverted() {
        XCTAssertEqual(AutoFillHost.normalize("https://Bücher.example/x"), "bücher.example")
    }
    
    func testIPv6Literal() {
        XCTAssertEqual(AutoFillHost.normalize("http://[::1]:8080/a"), "[::1]")
    }
    
    func testTrueAuthorityHostIsUsed() {
        XCTAssertEqual(AutoFillHost.normalize("evil.io/?next=https://github.com"), "evil.io")
        XCTAssertEqual(AutoFillHost.normalize("evil.io#://github.com"), "evil.io")
        XCTAssertEqual(AutoFillHost.normalize("https://github.com@evil.io/"), "evil.io")
        XCTAssertEqual(AutoFillHost.normalize("github.com:443@evil.io"), "evil.io")
        XCTAssertEqual(AutoFillHost.normalize("evil.io#@github.com"), "evil.io")
    }
    
    func testRefusesAmbiguousOrInvalidAuthority() {
        XCTAssertNil(AutoFillHost.normalize("https://evil.io\\@github.com"))
        XCTAssertNil(AutoFillHost.normalize("github.com\\evil.io"))
        XCTAssertNil(AutoFillHost.normalize("https://github.com:x.evil.io"))
        XCTAssertNil(AutoFillHost.normalize("github.com:anything"))
        XCTAssertNil(AutoFillHost.normalize("mailto:x@github.com"))
    }
}
