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

final class AutoFillRequestResolverTests: XCTestCase {
    private let id1 = UUID()
    private let id2 = UUID()
    
    private func env(
        available: Bool = true,
        blocked: Bool = false,
        pin: Bool = false,
        bypass: Bool = false,
        lockedOut: Bool = false
    ) -> AutoFillEnvironment {
        AutoFillEnvironment(
            isDataAvailable: available,
            isBlocked: blocked,
            isPINSet: pin,
            isPINBypassEnabled: bypass,
            isLockedOut: lockedOut
        )
    }
    
    private func service(_ secret: String, name: String = "Name") -> AutoFillService {
        AutoFillService(
            secret: secret,
            name: name,
            account: nil,
            issuer: nil,
            serviceTypeID: nil,
            iconType: .brand,
            iconTypeID: IconTypeID(),
            labelTitle: "NA",
            labelColor: .default,
            period: .period30,
            digits: .digits6,
            algorithm: .SHA1,
            tokenType: .totp
        )
    }
    
    private func association(_ id: UUID, secret: String, host: String = "example.com") -> AutoFillAssociation {
        AutoFillAssociation(id: id, secret: secret, host: host, createdAt: Date(timeIntervalSince1970: 0))
    }
    
    // MARK: quick
    
    func testQuickBlockedFails() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env(available: false, blocked: true, pin: true, lockedOut: true)
        )
        XCTAssertEqual(decision, .failed)
    }
    
    func testQuickDataUnavailableRequiresInteraction() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env(available: false, pin: true)
        )
        XCTAssertEqual(decision, .interactionRequired)
    }
    
    func testQuickDataUnavailableWithoutPINRequiresInteraction() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env(available: false)
        )
        XCTAssertEqual(decision, .interactionRequired)
    }
    
    func testQuickDataUnavailableWithBypassRequiresInteraction() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env(available: false, pin: true, bypass: true)
        )
        XCTAssertEqual(decision, .interactionRequired)
    }
    
    func testQuickBypassIgnoredDuringLockout() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env(pin: true, bypass: true, lockedOut: true)
        )
        XCTAssertEqual(decision, .interactionRequired)
    }
    
    func testQuickLockedOutWithoutPINRequiresInteraction() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env(lockedOut: true)
        )
        XCTAssertEqual(decision, .interactionRequired)
    }
    
    func testQuickPINWithoutBypassRequiresInteraction() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env(pin: true)
        )
        XCTAssertEqual(decision, .interactionRequired)
    }
    
    func testQuickProvidesWithPINAndBypass() {
        let expected = service("AAAA")
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in expected },
            environment: env(pin: true, bypass: true)
        )
        XCTAssertEqual(decision, .provide(expected))
    }
    
    func testQuickProvidesWithoutPINSet() {
        let expected = service("AAAA")
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in expected },
            environment: env()
        )
        XCTAssertEqual(decision, .provide(expected))
    }
    
    func testQuickPassesAssociationSecretToServiceClosure() {
        var received: String?
        _ = AutoFillRequestResolver.quick(
            recordIdentifier: id2.uuidString,
            associations: { [association(id1, secret: "AAAA"), association(id2, secret: "BBBB")] },
            service: { received = $0; return self.service("bbbb") },
            environment: env()
        )
        XCTAssertEqual(received, "BBBB")
    }
    
    func testQuickNotFoundWhenServiceTrashed() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id1.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in nil },
            environment: env()
        )
        XCTAssertEqual(decision, .notFound)
    }
    
    func testQuickNotFoundForGarbageIdentifier() {
        let associations = [association(id1, secret: "AAAA")]
        for identifier in ["abc", nil] {
            let decision = AutoFillRequestResolver.quick(
                recordIdentifier: identifier,
                associations: { associations },
                service: { _ in self.service("AAAA") },
                environment: env()
            )
            XCTAssertEqual(decision, .notFound)
        }
    }
    
    func testQuickNotFoundWhenAssociationMissing() {
        let decision = AutoFillRequestResolver.quick(
            recordIdentifier: id2.uuidString,
            associations: { [association(id1, secret: "AAAA")] },
            service: { _ in self.service("AAAA") },
            environment: env()
        )
        XCTAssertEqual(decision, .notFound)
    }
    
    func testQuickDoesNotReadDataWhenTheAnswerDoesNotNeedIt() {
        let environments = [
            env(blocked: true),
            env(available: false),
            env(lockedOut: true),
            env(pin: true, bypass: true, lockedOut: true),
            env(pin: true)
        ]
        for environment in environments {
            var readAssociations = false
            var readService = false
            _ = AutoFillRequestResolver.quick(
                recordIdentifier: id1.uuidString,
                associations: { readAssociations = true; return [association(id1, secret: "AAAA")] },
                service: { _ in readService = true; return self.service("AAAA") },
                environment: environment
            )
            XCTAssertFalse(readAssociations, "\(environment)")
            XCTAssertFalse(readService, "\(environment)")
        }
    }

    // MARK: service(recordIdentifier:)

    func testServiceForRecordIdentifierFindsTheAssociatedService() {
        let expected = service("bbbb")
        var received: String?
        let found = AutoFillRequestResolver.service(
            recordIdentifier: id2.uuidString,
            associations: [association(id1, secret: "AAAA"), association(id2, secret: "BBBB")],
            service: { received = $0; return expected }
        )
        XCTAssertEqual(found, expected)
        XCTAssertEqual(received, "BBBB")
    }

    func testServiceForRecordIdentifierNilForGarbageOrMissingIdentifier() {
        let associations = [association(id1, secret: "AAAA")]
        for identifier in ["abc", nil, id2.uuidString] {
            XCTAssertNil(
                AutoFillRequestResolver.service(
                    recordIdentifier: identifier,
                    associations: associations,
                    service: { _ in self.service("AAAA") }
                )
            )
        }
    }

    func testServiceForRecordIdentifierNilWhenServiceGone() {
        XCTAssertNil(
            AutoFillRequestResolver.service(
                recordIdentifier: id1.uuidString,
                associations: [association(id1, secret: "AAAA")],
                service: { _ in nil }
            )
        )
    }

    // MARK: initialScreen
    
    func testInitialScreenBlockedWinsOverEverything() {
        XCTAssertEqual(
            AutoFillRequestResolver.initialScreen(env(available: false, blocked: true, pin: true, lockedOut: true)),
            .blocked
        )
    }
    
    func testInitialScreenUnavailable() {
        XCTAssertEqual(AutoFillRequestResolver.initialScreen(env(available: false, lockedOut: true)), .unavailable)
    }
    
    func testUnavailableWinsOverNoPIN() {
        XCTAssertEqual(AutoFillRequestResolver.initialScreen(env(available: false, pin: false)), .unavailable)
    }
    
    func testInitialScreenLockedOutWinsOverVerify() {
        XCTAssertEqual(AutoFillRequestResolver.initialScreen(env(pin: true, lockedOut: true)), .lockedOut)
    }
    
    func testInitialScreenVerifyWhenPINSet() {
        XCTAssertEqual(AutoFillRequestResolver.initialScreen(env(pin: true)), .verify)
        XCTAssertEqual(AutoFillRequestResolver.initialScreen(env(pin: true, bypass: true)), .verify)
    }
    
    func testInitialScreenContentWithoutPIN() {
        XCTAssertEqual(AutoFillRequestResolver.initialScreen(env()), .content)
    }
    
    // MARK: list
    
    func testListProvidesSingleExactService() {
        let a = service("AAAA", name: "A")
        let decision = AutoFillRequestResolver.list(
            host: "example.com",
            associations: [association(id1, secret: "AAAA")],
            services: [service("ZZZZ"), a]
        )
        XCTAssertEqual(decision, .provide(a))
    }
    
    func testListMatchesSecretCaseInsensitively() {
        let a = service("aaaa", name: "A")
        let decision = AutoFillRequestResolver.list(
            host: "example.com",
            associations: [association(id1, secret: "AAAA")],
            services: [a]
        )
        XCTAssertEqual(decision, .provide(a))
    }
    
    func testListWithUppercaseAssociationSecrets() {
        let a = service("aaaa", name: "A")
        XCTAssertEqual(
            AutoFillRequestResolver.list(
                host: "example.com",
                associations: [association(id1, secret: "AAAA")],
                services: [a]
            ),
            .provide(a)
        )
        let b = service("bbbb", name: "B")
        let other = service("cccc", name: "C")
        XCTAssertEqual(
            AutoFillRequestResolver.list(
                host: "example.com",
                associations: [association(id1, secret: "AAAA"), association(id2, secret: "BBBB")],
                services: [other, a, b]
            ),
            .showList(suggested: [a, b])
        )
    }
    
    func testListTwoAssociationsOfOneServiceStillProvides() {
        let a = service("AAAA", name: "A")
        let decision = AutoFillRequestResolver.list(
            host: "example.com",
            associations: [association(id1, secret: "AAAA"), association(id2, secret: "AAAA")],
            services: [a]
        )
        XCTAssertEqual(decision, .provide(a))
    }
    
    func testListTwoExactServicesShowsListWithBothFirst() {
        let a = service("AAAA", name: "A")
        let b = service("BBBB", name: "B")
        let other = service("CCCC", name: "C")
        let decision = AutoFillRequestResolver.list(
            host: "example.com",
            associations: [association(id1, secret: "AAAA"), association(id2, secret: "BBBB")],
            services: [other, a, b]
        )
        XCTAssertEqual(decision, .showList(suggested: [a, b]))
    }
    
    func testListExactAssociationToMissingServiceShowsList() {
        let decision = AutoFillRequestResolver.list(
            host: "example.com",
            associations: [association(id1, secret: "AAAA")],
            services: [service("ZZZZ")]
        )
        XCTAssertEqual(decision, .showList(suggested: []))
    }
    
    func testListWithoutHostShowsEmptyList() {
        let decision = AutoFillRequestResolver.list(
            host: nil,
            associations: [association(id1, secret: "AAAA")],
            services: [service("AAAA")]
        )
        XCTAssertEqual(decision, .showList(suggested: []))
    }
}
