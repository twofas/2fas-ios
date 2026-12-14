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

final class AutoFillFlowTests: XCTestCase {
    private var session: AutoFillFlowSessionFake!
    private var shown: [String] = []
    private var lastList: (categories: [AutoFillCategory], suggested: [AutoFillService])?
    private var completed: [String] = []
    private var cancelled: [AutoFillFlowCancelReason] = []

    private let github = AutoFillFlowTests.service("GITHUB", name: "GitHub")
    private let gitlab = AutoFillFlowTests.service("GITLAB", name: "GitLab")

    override func setUp() {
        super.setUp()
        session = AutoFillFlowSessionFake()
        session.services = [github, gitlab]
        shown = []
        lastList = nil
        completed = []
        cancelled = []
    }

    override func tearDown() {
        session = nil
        super.tearDown()
    }

    // MARK: - Before verification

    func testListWithPINRevealsNothingBeforeVerification() {
        let flow = makeFlow(mode: .list)
        flow.start()

        XCTAssertEqual(shown, ["verify"])
        XCTAssertTrue(flow.categories(search: "git").isEmpty)
        flow.select(github, link: true)
        XCTAssertEqual(session.associationReads, 0)
        XCTAssertEqual(session.categoryReads, 0)
        XCTAssertEqual(session.serviceReads, 0)
        XCTAssertEqual(session.linked, [])
        XCTAssertEqual(completed, [])
        XCTAssertEqual(cancelled, [])

        XCTAssertEqual(flow.verify(pin: "1234"), .accepted)
        XCTAssertEqual(shown, ["verify", "list"])
        XCTAssertEqual(flow.categories(search: "git").count, 1)
    }

    func testSingleWithPINProvidesNothingBeforeVerification() {
        let association = session.associate(github, host: "github.com")
        let flow = makeFlow(mode: .single(recordIdentifier: association.id.uuidString))
        flow.start()

        XCTAssertEqual(shown, ["verify"])
        XCTAssertEqual(session.associationReads, 0)
        XCTAssertEqual(session.serviceReads, 0)
        XCTAssertEqual(completed, [])

        XCTAssertEqual(flow.verify(pin: "1234"), .accepted)
        XCTAssertEqual(completed, ["code-GITHUB"])
        XCTAssertEqual(cancelled, [])
    }

    func testSingleWithoutMatchingIdentityCancels() {
        session.environment.isPINSet = false
        let flow = makeFlow(mode: .single(recordIdentifier: UUID().uuidString))
        flow.start()

        XCTAssertEqual(completed, [])
        XCTAssertEqual(cancelled, [.credentialIdentityNotFound])
    }

    func testWrongPINKeepsVerification() {
        let flow = makeFlow(mode: .list)
        flow.start()

        XCTAssertEqual(flow.verify(pin: "0000"), .rejected)

        XCTAssertEqual(shown, ["verify"])
        XCTAssertEqual(session.categoryReads, 0)
        XCTAssertEqual(completed, [])
        XCTAssertEqual(flow.biometryType, .faceID)
    }

    // MARK: - Lockout

    func testLockOutDuringVerificationSwitchesScreenAndRefusesBiometry() {
        session.lockOutAfterWrongPIN = true
        let flow = makeFlow(mode: .list)
        flow.start()
        // A prompt is up when the wrong PIN starts the lockout
        var biometryResults: [Bool] = []
        flow.verifyUsingBiometry { biometryResults.append($0) }
        XCTAssertEqual(session.biometryRequests, 1)

        XCTAssertEqual(flow.verify(pin: "0000"), .lockedOut)

        XCTAssertEqual(shown, ["verify", "lockedOut"])
        XCTAssertEqual(flow.biometryType, .none)
        session.finishBiometry(true)
        XCTAssertEqual(biometryResults, [false])
        flow.verifyUsingBiometry { biometryResults.append($0) }
        XCTAssertEqual(biometryResults, [false, false])
        XCTAssertEqual(session.biometryRequests, 1)
        XCTAssertEqual(flow.verify(pin: "1234"), .rejected)
        XCTAssertEqual(shown, ["verify", "lockedOut"])
        XCTAssertEqual(session.categoryReads, 0)
        XCTAssertEqual(completed, [])
    }

    func testLockOutEndedDecidesAgain() {
        session.environment.isLockedOut = true
        session.isLockedOut = true
        let flow = makeFlow(mode: .list)
        flow.start()
        XCTAssertEqual(shown, ["lockedOut"])

        // Still locked
        flow.lockOutEnded()
        XCTAssertEqual(shown, ["lockedOut"])

        session.isLockedOut = false
        session.environment.isLockedOut = false
        flow.lockOutEnded()

        XCTAssertEqual(shown, ["lockedOut", "verify"])
        XCTAssertEqual(session.categoryReads, 0)

        // Only from the lockout screen
        flow.lockOutEnded()
        XCTAssertEqual(shown, ["lockedOut", "verify"])
    }

    func testLockOutEndedFollowsTheResolver() {
        session.environment.isLockedOut = true
        session.isLockedOut = true
        let flow = makeFlow(mode: .list)
        flow.start()

        session.isLockedOut = false
        session.environment.isLockedOut = false
        session.environment.isBlocked = true
        flow.lockOutEnded()

        XCTAssertEqual(shown, ["lockedOut", "blocked"])
        XCTAssertEqual(completed, [])
    }

    // MARK: - Biometry

    func testBiometrySuccessAdvancesFromVerification() {
        let flow = makeFlow(mode: .list)
        flow.start()
        var results: [Bool] = []

        flow.verifyUsingBiometry { results.append($0) }
        session.finishBiometry(true)

        XCTAssertEqual(results, [true])
        XCTAssertEqual(shown, ["verify", "list"])
    }

    func testBiometryFailureKeepsVerification() {
        let flow = makeFlow(mode: .list)
        flow.start()
        var results: [Bool] = []

        flow.verifyUsingBiometry { results.append($0) }
        session.finishBiometry(false)

        XCTAssertEqual(results, [false])
        XCTAssertEqual(shown, ["verify"])
    }

    func testBiometryIgnoredOutsideVerification() {
        session.environment.isPINSet = false
        let flow = makeFlow(mode: .list)
        flow.start()
        var results: [Bool] = []

        flow.verifyUsingBiometry { results.append($0) }

        XCTAssertEqual(results, [false])
        XCTAssertEqual(session.biometryRequests, 0)
        XCTAssertEqual(flow.biometryType, .none)
        XCTAssertEqual(shown, ["list"])
    }

    // MARK: - Blocked and unavailable

    func testBlockedNeverAdvances() {
        session.environment.isBlocked = true
        assertNeverAdvances(expected: "blocked")
    }

    func testUnavailableNeverAdvances() {
        session.environment.isDataAvailable = false
        assertNeverAdvances(expected: "unavailable")
    }

    // MARK: - Finishing

    func testNothingHappensAfterCompletion() {
        session.environment.isPINSet = false
        let flow = makeFlow(mode: .list)
        flow.start()

        flow.select(github, link: false)
        flow.select(gitlab, link: true)
        flow.userCanceled()
        flow.start()
        flow.lockOutEnded()
        XCTAssertEqual(flow.verify(pin: "1234"), .rejected)
        XCTAssertTrue(flow.categories(search: nil).isEmpty)

        XCTAssertEqual(completed, ["code-GITHUB"])
        XCTAssertEqual(cancelled, [])
        XCTAssertEqual(shown, ["list"])
        XCTAssertEqual(session.linked, [])
    }

    func testNothingHappensAfterCancel() {
        let flow = makeFlow(mode: .list)
        flow.start()

        flow.userCanceled()
        flow.userCanceled()
        XCTAssertEqual(flow.verify(pin: "1234"), .rejected)
        var results: [Bool] = []
        flow.verifyUsingBiometry { results.append($0) }
        flow.start()
        flow.select(github, link: true)

        XCTAssertEqual(cancelled, [.userCanceled])
        XCTAssertEqual(completed, [])
        XCTAssertEqual(results, [false])
        XCTAssertEqual(session.biometryRequests, 0)
        XCTAssertEqual(shown, ["verify"])
    }

    func testBiometryEndingAfterCancelIsIgnored() {
        let flow = makeFlow(mode: .list)
        flow.start()
        var results: [Bool] = []
        flow.verifyUsingBiometry { results.append($0) }

        flow.userCanceled()
        session.finishBiometry(true)

        XCTAssertEqual(results, [false])
        XCTAssertEqual(shown, ["verify"])
        XCTAssertEqual(completed, [])
        XCTAssertEqual(cancelled, [.userCanceled])
    }

    // MARK: - Selection

    func testSelectIgnoredWhenNotShowingContent() {
        let association = session.associate(github, host: "github.com")
        let single = makeFlow(mode: .single(recordIdentifier: association.id.uuidString))
        single.start()
        single.select(github, link: true)

        let list = makeFlow(mode: .list)
        list.start()
        list.select(github, link: true)

        XCTAssertEqual(completed, [])
        XCTAssertEqual(session.linked, [])
    }

    func testListWithOneExactAssociationProvidesAfterVerification() {
        session.associate(github, host: "github.com")
        let flow = makeFlow(mode: .list)
        flow.start()
        XCTAssertEqual(completed, [])

        XCTAssertEqual(flow.verify(pin: "1234"), .accepted)

        XCTAssertEqual(completed, ["code-GITHUB"])
        XCTAssertEqual(shown, ["verify"])
    }

    func testListShowsSuggestions() {
        session.environment.isPINSet = false
        let flow = makeFlow(mode: .list)
        flow.start()

        XCTAssertEqual(shown, ["list"])
        XCTAssertEqual(lastList?.suggested, [github])
        XCTAssertEqual(lastList?.categories.flatMap(\.services), [github, gitlab])
    }

    func testSelectWithLinkingLinksOnceAndCompletes() {
        session.environment.isPINSet = false
        let flow = makeFlow(mode: .list)
        flow.start()

        flow.select(gitlab, link: true)

        XCTAssertEqual(session.linked, ["GITLAB"])
        XCTAssertEqual(completed, ["code-GITLAB"])
    }

    func testSelectCompletesWhenLinkingFails() {
        session.environment.isPINSet = false
        session.linkFails = true
        let flow = makeFlow(mode: .list)
        flow.start()

        flow.select(gitlab, link: true)

        XCTAssertEqual(session.linked, ["GITLAB"])
        XCTAssertEqual(completed, ["code-GITLAB"])
        XCTAssertEqual(cancelled, [])
    }

    func testSelectWithoutLinkingDoesNotLink() {
        session.environment.isPINSet = false
        let flow = makeFlow(mode: .list)
        flow.start()

        flow.select(gitlab, link: false)

        XCTAssertEqual(session.linked, [])
        XCTAssertEqual(completed, ["code-GITLAB"])
    }

    /// Owner decision: the list doesn't link a pick unless the user turns it on
    func testLinkingIsOffByDefault() {
        XCTAssertFalse(AutoFillFlow.linksPermanentlyByDefault)
        session.environment.isPINSet = false
        let flow = makeFlow(mode: .list)
        flow.start()

        flow.select(gitlab, link: AutoFillFlow.linksPermanentlyByDefault)

        XCTAssertEqual(session.linked, [])
        XCTAssertEqual(completed, ["code-GITLAB"])
    }
}

// MARK: - Helpers

private extension AutoFillFlowTests {
    func makeFlow(mode: AutoFillFlowMode) -> AutoFillFlow {
        AutoFillFlow(
            session: session,
            mode: mode,
            biometryReason: "reason",
            show: { [weak self] in self?.record($0) },
            complete: { [weak self] in self?.completed.append($0) },
            cancel: { [weak self] in self?.cancelled.append($0) }
        )
    }

    func record(_ state: AutoFillFlowState) {
        switch state {
        case .blocked: shown.append("blocked")
        case .unavailable: shown.append("unavailable")
        case .lockedOut: shown.append("lockedOut")
        case .verify: shown.append("verify")
        case .list(let categories, let suggested):
            shown.append("list")
            lastList = (categories, suggested)
        }
    }

    func assertNeverAdvances(expected: String, file: StaticString = #filePath, line: UInt = #line) {
        session.associate(github, host: "github.com")
        let flow = makeFlow(mode: .list)
        flow.start()

        XCTAssertEqual(flow.verify(pin: "1234"), .rejected, file: file, line: line)
        var results: [Bool] = []
        flow.verifyUsingBiometry { results.append($0) }
        flow.lockOutEnded()
        flow.select(github, link: true)

        XCTAssertEqual(shown, [expected], file: file, line: line)
        XCTAssertEqual(results, [false], file: file, line: line)
        XCTAssertTrue(flow.categories(search: nil).isEmpty, file: file, line: line)
        XCTAssertEqual(completed, [], file: file, line: line)
        XCTAssertEqual(cancelled, [], file: file, line: line)
        XCTAssertEqual(session.associationReads, 0, file: file, line: line)
        XCTAssertEqual(session.categoryReads, 0, file: file, line: line)
        XCTAssertEqual(session.biometryRequests, 0, file: file, line: line)
        XCTAssertEqual(session.linked, [], file: file, line: line)
    }

    static func service(_ secret: String, name: String) -> AutoFillService {
        AutoFillService(
            secret: secret,
            name: name,
            account: nil,
            issuer: nil,
            serviceTypeID: nil,
            iconType: .label,
            iconTypeID: IconTypeID(),
            labelTitle: "NA",
            labelColor: .default,
            period: .period30,
            digits: .digits6,
            algorithm: .SHA1,
            tokenType: .totp
        )
    }
}

/// The PIN is "1234". The flow sees only what the session reports, the counters tell what it read.
private final class AutoFillFlowSessionFake: AutoFillFlowSession {
    struct LinkFailure: Error {}

    var host: String? = "github.com"
    var environment = AutoFillEnvironment(
        isDataAvailable: true,
        isBlocked: false,
        isPINSet: true,
        isPINBypassEnabled: false,
        isLockedOut: false
    )
    var codeLength = 4
    var isLockedOut = false
    var secondsTillUnlock = 0
    var lockOutAfterWrongPIN = false
    var linkFails = false
    var services: [AutoFillService] = []
    var storedAssociations: [AutoFillAssociation] = []

    private(set) var associationReads = 0
    private(set) var categoryReads = 0
    private(set) var serviceReads = 0
    private(set) var biometryRequests = 0
    private(set) var linked: [String] = []
    private var biometryCompletion: ((Bool) -> Void)?

    var biometryType: BiometryType { isLockedOut ? .none : .faceID }

    func verifyPIN(_ pin: String) -> Bool {
        guard !isLockedOut else { return false }
        if pin == "1234" { return true }
        if lockOutAfterWrongPIN {
            isLockedOut = true
        }
        return false
    }

    func authenticateUsingBiometry(reason: String, completion: @escaping (Bool) -> Void) {
        biometryRequests += 1
        biometryCompletion = completion
    }

    func finishBiometry(_ success: Bool) {
        let completion = biometryCompletion
        biometryCompletion = nil
        completion?(success)
    }

    func associations() -> [AutoFillAssociation] {
        associationReads += 1
        return storedAssociations
    }

    func categories(search: String?) -> [AutoFillCategory] {
        categoryReads += 1
        return [AutoFillCategory(name: nil, services: services)]
    }

    func service(for secret: String) -> AutoFillService? {
        serviceReads += 1
        return services.first { $0.secret.caseInsensitiveCompare(secret) == .orderedSame }
    }

    func link(_ service: AutoFillService) throws {
        linked.append(service.secret)
        if linkFails {
            throw LinkFailure()
        }
    }

    func code(for service: AutoFillService) -> String {
        "code-\(service.secret)"
    }

    @discardableResult
    func associate(_ service: AutoFillService, host: String) -> AutoFillAssociation {
        let association = AutoFillAssociation(id: UUID(), secret: service.secret, host: host, createdAt: Date())
        storedAssociations.append(association)
        return association
    }
}
