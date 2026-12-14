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

final class AutoFillMatcherTests: XCTestCase {
    private func service(
        _ secret: String,
        _ name: String,
        account: String? = nil,
        issuer: String? = nil
    ) -> AutoFillService {
        AutoFillService(
            secret: secret,
            name: name,
            account: account,
            issuer: issuer,
            serviceTypeID: nil,
            iconType: .label,
            iconTypeID: UUID(),
            labelTitle: String(name.prefix(2)),
            labelColor: .lightBlue,
            period: .period30,
            digits: .digits6,
            algorithm: .SHA1,
            tokenType: .totp
        )
    }
    
    private func association(_ secret: String, _ host: String) -> AutoFillAssociation {
        AutoFillAssociation(id: UUID(), secret: secret, host: host, createdAt: Date(timeIntervalSince1970: 0))
    }
    
    private lazy var gh1 = service("gh1", "GitHub", account: "a@x")
    private lazy var gh2 = service("gh2", "GitHub", account: "b@x")
    private lazy var al = service("al", "Allegro")
    private lazy var ms = service("ms", "Microsoft", issuer: "Microsoft")
    private var all: [AutoFillService] { [gh1, gh2, al, ms] }
    
    private func suggested(
        _ host: String,
        _ associations: [AutoFillAssociation],
        _ services: [AutoFillService]
    ) -> [AutoFillService] {
        AutoFillMatcher.suggested(host: host, associations: associations, services: services)
    }
    
    private func secrets(_ list: [AutoFillService]) -> [String] { list.map(\.secret) }
    
    func testSuggestedMatchesSecretCaseInsensitively() {
        let lower = service("abcd", "Zzz")
        let other = service("efgh", "Yyy")
        XCTAssertEqual(
            suggested("github.com", [association("ABCD", "github.com")], [other, lower]),
            [lower]
        )
        XCTAssertEqual(
            suggested("login.github.com", [association("ABCD", "github.com")], [other, lower]),
            [lower]
        )
        // Exact group still comes before the suffix group.
        XCTAssertEqual(
            suggested(
                "login.github.com",
                [association("EFGH", "github.com"), association("ABCD", "login.github.com")],
                [other, lower]
            ),
            [lower, other]
        )
    }
    
    func testExactRequiresEqualHost() {
        let a1 = association("gh1", "github.com")
        let a2 = association("al", "allegro.pl")
        XCTAssertEqual(AutoFillMatcher.exact(host: "github.com", in: [a1, a2]), [a1])
        XCTAssertTrue(AutoFillMatcher.exact(host: "gist.github.com", in: [a1, a2]).isEmpty)
        XCTAssertTrue(AutoFillMatcher.exact(host: "github.com.evil.io", in: [a1, a2]).isEmpty)
    }
    
    func testSuggestedOrder() {
        let result = AutoFillMatcher.suggested(
            host: "login.github.com",
            associations: [association("gh2", "login.github.com"), association("gh1", "github.com")],
            services: all
        )
        XCTAssertEqual(secrets(result), ["gh2", "gh1"])
    }
    
    func testSuggestedByNameOrIssuer() {
        XCTAssertTrue(suggested("login.microsoftonline.com", [], all).isEmpty)
        XCTAssertEqual(secrets(suggested("account.microsoft.com", [], all)), ["ms"])
    }
    
    func testSuggestedByNameIgnoresLookalikeHosts() {
        XCTAssertTrue(suggested("github.com.evil.io", [], all).isEmpty)
        XCTAssertTrue(suggested("github.evil.io", [], all).isEmpty)
        // `github.io` is a hosting suffix: the registrable label is "foo".
        XCTAssertTrue(suggested("foo.github.io", [], all).isEmpty)
        // `xyz.io` isn't a known suffix: the registrable label is "xyz".
        XCTAssertTrue(suggested("evil.github.xyz.io", [], all).isEmpty)
    }
    
    func testSuggestedByNameUnderRealPublicSuffix() {
        XCTAssertEqual(secrets(suggested("github.com", [], all)), ["gh1", "gh2"])
        // Expected limitation: `com.io` is a real public suffix, so `github.com.io` is a registrable domain like
        // `github.<other-tld>` and is name-matched; automatic filling never relies on name suggestions.
        XCTAssertEqual(secrets(suggested("evil.github.com.io", [], all)), ["gh1", "gh2"])
    }
    
    func testSuggestedByNameUsesRegistrableLabel() {
        let example = service("ex", "Example")
        XCTAssertEqual(secrets(suggested("account.microsoft.com", [], all)), ["ms"])
        XCTAssertEqual(secrets(suggested("login.example.co.uk", [], [example])), ["ex"])
        XCTAssertEqual(secrets(suggested("example.co.uk", [], [example])), ["ex"])
        XCTAssertEqual(secrets(suggested("github.com", [], all)), ["gh1", "gh2"])
        // The label left of the TLD, also when it looks like a second-level suffix: the host has only two labels
        XCTAssertTrue(suggested("example.co", [], [service("co", "co")]).isEmpty)
        XCTAssertTrue(suggested("login.example.co.uk", [], [service("lg", "login")]).isEmpty)
    }
    
    func testSuggestedByNameNeverMatchesWWW() {
        let www = service("w", "www")
        XCTAssertTrue(suggested("www.com", [], [www]).isEmpty)
        XCTAssertTrue(suggested("www.co.uk", [], [www]).isEmpty)
    }
    
    func testSuggestedIgnoresTLDAndWWW() {
        let com = service("c", "com")
        let www = service("w", "www")
        XCTAssertTrue(suggested("example.com", [], [com, www]).isEmpty)
    }
    
    func testSuggestedNameIgnoresWhitespaceAndCase() {
        let svc = service("x", "Git Hub")
        XCTAssertEqual(secrets(suggested("github.com", [], [svc])), ["x"])
    }
    
    func testSuffixDoesNotMatchLookalike() {
        let associations = [association("gh1", "github.com")]
        XCTAssertTrue(AutoFillMatcher.exact(host: "github.com.evil.io", in: associations).isEmpty)
        // Neither group (2) nor group (3): "github" isn't the registrable label of the host, "evil" is.
        XCTAssertTrue(suggested("github.com.evil.io", associations, [gh1, al]).isEmpty)
        XCTAssertTrue(suggested("github.com.evil.io", associations, all).isEmpty)
        // A service not matching by name must not be suggested through the lookalike association.
        let renamed = service("gh1", "Other")
        XCTAssertTrue(suggested("github.com.evil.io", associations, [renamed]).isEmpty)
    }
    
    func testSuffixMatchesInBothDirections() {
        let svc = service("s1", "Other")
        XCTAssertEqual(secrets(suggested("a.example.com", [association("s1", "example.com")], [svc])), ["s1"])
        XCTAssertEqual(secrets(suggested("example.com", [association("s1", "a.example.com")], [svc])), ["s1"])
    }
    
    func testNoDuplicates() {
        let result = AutoFillMatcher.suggested(
            host: "github.com",
            associations: [
                association("gh1", "github.com"),
                association("gh1", "github.com"),
                association("gh1", "x.github.com")
            ],
            services: all
        )
        XCTAssertEqual(secrets(result), ["gh1", "gh2"])
    }
}
