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

final class AutoFillKnownSuffixesTests: XCTestCase {
    private func label(_ host: String) -> String? {
        AutoFillKnownSuffixes.registrableLabel(of: host)
    }

    func testLabelLeftOfTLD() {
        XCTAssertEqual(label("example.com"), "example")
        XCTAssertEqual(label("a.b.example.com"), "example")
        XCTAssertEqual(label("account.microsoft.com"), "microsoft")
    }

    func testLabelLeftOfKnownSecondLevelSuffix() {
        XCTAssertEqual(label("login.example.co.uk"), "example")
        XCTAssertEqual(label("shop.example.com.pl"), "example")
        // `com.io` is a real public suffix, so `github.com.io` is registrable by anyone – a name suggestion there is
        // the same class as `github.<other-tld>`.
        XCTAssertEqual(label("evil.github.com.io"), "github")
    }

    func testUnknownPairFallsBackToTLD() {
        XCTAssertEqual(label("evil.github.xyz.io"), "xyz")
        XCTAssertEqual(label("github.com.evil.io"), "evil")
        XCTAssertEqual(label("example.zzunknown"), "example")
    }

    func testHostingSuffixes() {
        XCTAssertEqual(label("foo.github.io"), "foo")
        XCTAssertNil(label("github.io"))
    }

    func testNoLabelLeftOfSuffix() {
        XCTAssertNil(label("co.uk"))
        XCTAssertNil(label("com"))
    }

    func testNeverWWW() {
        XCTAssertNil(label("www.com"))
        XCTAssertNil(label("www.co.uk"))
    }

    func testInvalidHosts() {
        for host in ["", ".com", "a..b", "example.com.", "192.168.1.10", "[::1]", "::1"] {
            XCTAssertNil(label(host), host)
        }
    }

    func testEmbeddedData() {
        let all = AutoFillKnownSuffixes.all
        XCTAssertEqual(all, all.sorted())
        XCTAssertEqual(Set(all).count, all.count)
        for entry in all {
            XCTAssertEqual(entry, entry.lowercased(), entry)
            let labels = entry.split(separator: ".", omittingEmptySubsequences: false)
            XCTAssertGreaterThanOrEqual(labels.count, 2, entry)
            XCTAssertFalse(labels.contains(where: \.isEmpty), entry)
        }
        for entry in ["co.uk", "com.au", "com.pl", "com.io", "github.io"] {
            XCTAssertTrue(all.contains(entry), entry)
        }
        XCTAssertFalse(all.contains("com.zzunknown"))
        XCTAssertFalse(all.contains("xyz.io"))
    }
}
