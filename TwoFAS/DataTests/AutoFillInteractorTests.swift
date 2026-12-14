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
import CryptoKit
import Common
@testable import Data
@testable import Protection

@MainActor
final class AutoFillInteractorTests: XCTestCase {
    private var directory: URL!
    private var inbox: AutoFillInbox!
    private var storage: AutoFillStoringFake!
    private var identityStore: AutoFillIdentityStoreFake!
    private var interactor: AutoFillInteractor!

    override func setUp() async throws {
        try await super.setUp()
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("AutoFillInteractorTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        inbox = AutoFillInbox(
            cipher: LocalStorageCipherCore(dataKey: SymmetricKey(size: .bits256)),
            directory: directory
        )
        storage = AutoFillStoringFake()
        identityStore = AutoFillIdentityStoreFake()
        interactor = AutoFillInteractor(storage: storage, inbox: inbox, identityStore: identityStore)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: directory)
        interactor = nil
        identityStore = nil
        storage = nil
        inbox = nil
        try await super.tearDown()
    }

    // MARK: - Merge

    func testMergeMovesInboxToStoreAndClearsIt() async throws {
        storage.services = [service("aaaa"), service("bbbb")]
        let first = association(secret: "aaaa", host: "github.com")
        let second = association(secret: "bbbb", host: "gitlab.com")
        try inbox.append(first)
        try inbox.append(second)

        interactor.mergeInboxAndReconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(Set(storage.associations.map(\.id)), [first.id, second.id])
        XCTAssertEqual(inbox.read(), [])
        XCTAssertEqual(identityStore.replaced.last.map(Set.init), [
            AutoFillIdentity(host: "github.com", label: "Name", recordIdentifier: first.id.uuidString),
            AutoFillIdentity(host: "gitlab.com", label: "Name", recordIdentifier: second.id.uuidString)
        ])
    }

    func testMergeSkipsEntriesForMissingService() async throws {
        storage.services = [service("aaaa")]
        let existing = association(secret: "aaaa", host: "github.com")
        let missing = association(secret: "zzzz", host: "gitlab.com")
        try inbox.append(existing)
        try inbox.append(missing)

        interactor.mergeInboxAndReconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(storage.associations.map(\.id), [existing.id])
        XCTAssertEqual(inbox.read(), [])
    }

    func testMergeSkipsDuplicateOfStoredPair() async throws {
        storage.services = [service("aaaa")]
        let stored = association(secret: "aaaa", host: "github.com")
        storage.createAutoFillAssociation(stored)
        try inbox.append(association(secret: "AAAA", host: "github.com"))

        interactor.mergeInboxAndReconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(storage.associations.map(\.id), [stored.id])
        XCTAssertEqual(inbox.read(), [])
    }

    func testMergeDoesNothingWhenDataUnavailable() async throws {
        storage.services = [service("aaaa")]
        storage.isLocalDataUnavailable = true
        let entry = association(secret: "aaaa", host: "github.com")
        try inbox.append(entry)

        interactor.mergeInboxAndReconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(inbox.read(), [entry])
        XCTAssertEqual(storage.associations, [])
        XCTAssertEqual(identityStore.calls, [])
    }

    func testMergeKeepsEntriesAppendedDuringMerge() async throws {
        storage.services = [service("aaaa"), service("bbbb")]
        let first = association(secret: "aaaa", host: "github.com")
        let late = association(secret: "bbbb", host: "gitlab.com")
        try inbox.append(first)
        var appended = false
        storage.onCreate = { [inbox] _ in
            guard !appended else { return }
            appended = true
            // The extension adds an entry while the app is storing the batch it read
            try? inbox?.append(late)
        }

        interactor.mergeInboxAndReconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(storage.associations.map(\.id), [first.id])
        XCTAssertEqual(inbox.read(), [late])
    }

    func testMergePrunesOrphanedAssociations() async throws {
        storage.services = [service("aaaa"), service("bbbb")]
        let kept = association(secret: "aaaa", host: "github.com")
        storage.createAutoFillAssociation(kept)
        // Its service was trashed or deleted by a sync or an import
        storage.createAutoFillAssociation(association(secret: "zzzz", host: "gitlab.com"))
        let merged = association(secret: "bbbb", host: "bitbucket.org")
        try inbox.append(merged)

        interactor.mergeInboxAndReconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(storage.removeOrphansCount, 1)
        XCTAssertEqual(storage.associations.map(\.id), [kept.id, merged.id])
        XCTAssertEqual(identityStore.replaced.last.map(Set.init), [
            AutoFillIdentity(host: "github.com", label: "Name", recordIdentifier: kept.id.uuidString),
            AutoFillIdentity(host: "bitbucket.org", label: "Name", recordIdentifier: merged.id.uuidString)
        ])
    }

    func testMergeDoesNotPruneWhenDataUnavailable() async {
        storage.services = []
        storage.createAutoFillAssociation(association(secret: "aaaa", host: "github.com"))
        storage.isLocalDataUnavailable = true

        interactor.mergeInboxAndReconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(storage.removeOrphansCount, 0)
        XCTAssertEqual(storage.associations.count, 1)
    }

    // MARK: - Reconcile

    func testReconcileSkipsWhenDataUnavailable() async {
        storage.services = [service("aaaa")]
        storage.createAutoFillAssociation(association(secret: "aaaa", host: "github.com"))
        storage.isLocalDataUnavailable = true

        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(identityStore.calls, [])
    }

    func testReconcileReplacesWithAllAssociations() async {
        storage.services = [
            service("aaaa", name: "GitHub", account: "john@example.com"),
            service("bbbb", name: "GitLab", account: nil),
            service("cccc", name: "Bitbucket", account: "")
        ]
        let first = association(secret: "aaaa", host: "github.com")
        let second = association(secret: "bbbb", host: "gitlab.com")
        let third = association(secret: "cccc", host: "bitbucket.org")
        storage.createAutoFillAssociation(first)
        storage.createAutoFillAssociation(second)
        storage.createAutoFillAssociation(third)

        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(identityStore.replaced.count, 1)
        XCTAssertEqual(identityStore.replaced.last.map(Set.init), [
            AutoFillIdentity(host: "github.com", label: "john@example.com", recordIdentifier: first.id.uuidString),
            AutoFillIdentity(host: "gitlab.com", label: "GitLab", recordIdentifier: second.id.uuidString),
            AutoFillIdentity(host: "bitbucket.org", label: "Bitbucket", recordIdentifier: third.id.uuidString)
        ])
    }

    func testReconcileSkipsWhenStoreDisabled() async {
        storage.services = [service("aaaa")]
        storage.createAutoFillAssociation(association(secret: "aaaa", host: "github.com"))
        identityStore.enabled = false

        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(identityStore.calls, [.isEnabled])
    }

    func testReconcileOmitsAssociationsOfHOTPOrMissingServices() async {
        storage.services = [service("aaaa"), service("bbbb", tokenType: .hotp)]
        let kept = association(secret: "aaaa", host: "github.com")
        storage.createAutoFillAssociation(kept)
        storage.createAutoFillAssociation(association(secret: "bbbb", host: "gitlab.com"))
        storage.createAutoFillAssociation(association(secret: "zzzz", host: "bitbucket.org"))

        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(identityStore.replaced.last, [
            AutoFillIdentity(host: "github.com", label: "Name", recordIdentifier: kept.id.uuidString)
        ])
    }

    func testReconcileCallsRunInOrder() async {
        storage.services = [service("aaaa")]
        storage.createAutoFillAssociation(association(secret: "aaaa", host: "github.com"))
        identityStore.replaceDelays = [0.2]
        var isFirst = true
        identityStore.onReplaceStart = { [storage, interactor] in
            guard isFirst else { return }
            isFirst = false
            // A later change arrives while the first, slower replacement is still running
            storage?.createAutoFillAssociation(self.association(secret: "aaaa", host: "gitlab.com"))
            interactor?.reconcile()
        }

        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(identityStore.finished.map { $0.map(\.host).sorted() }, [
            ["github.com"],
            ["github.com", "gitlab.com"]
        ])
    }

    // MARK: - CRUD

    func testAddNormalizesAndRejects() async {
        storage.services = [service("aaaa")]

        let result = interactor.addAssociation(rawHost: "https://WWW.GitHub.com/x", secret: "aaaa")
        guard case .added(let added) = result else {
            return XCTFail("Expected .added, got \(result)")
        }
        XCTAssertEqual(added.host, "github.com")
        XCTAssertEqual(storage.associations.map(\.host), ["github.com"])

        XCTAssertEqual(interactor.addAssociation(rawHost: "https://WWW.GitHub.com/x", secret: "aaaa"), .duplicate)
        XCTAssertEqual(interactor.addAssociation(rawHost: "github.com", secret: "AAAA"), .duplicate)
        XCTAssertEqual(interactor.addAssociation(rawHost: "not a host", secret: "aaaa"), .invalidHost)
        XCTAssertEqual(storage.associations.count, 1)

        await interactor.waitForPendingReconcile()
        XCTAssertEqual(identityStore.replaced.last, [
            AutoFillIdentity(host: "github.com", label: "Name", recordIdentifier: added.id.uuidString)
        ])
    }

    func testAssociationsForSecret() {
        let first = association(secret: "aaaa", host: "gitlab.com")
        let second = association(secret: "aaaa", host: "github.com")
        storage.createAutoFillAssociation(first)
        storage.createAutoFillAssociation(second)
        storage.createAutoFillAssociation(association(secret: "bbbb", host: "example.com"))

        XCTAssertEqual(interactor.associations(for: "aaaa").map(\.id), [second.id, first.id])
    }

    func testRemoveAssociationReconciles() async {
        storage.services = [service("aaaa")]
        let removed = association(secret: "aaaa", host: "github.com")
        let kept = association(secret: "aaaa", host: "gitlab.com")
        storage.createAutoFillAssociation(removed)
        storage.createAutoFillAssociation(kept)

        interactor.removeAssociation(storage.associations[0])
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(storage.associations.map(\.id), [kept.id])
        XCTAssertEqual(identityStore.replaced.last, [
            AutoFillIdentity(host: "gitlab.com", label: "Name", recordIdentifier: kept.id.uuidString)
        ])
    }

    func testRemoveForSecretReconciles() async {
        storage.services = [service("aaaa"), service("bbbb")]
        let kept = association(secret: "bbbb", host: "gitlab.com")
        storage.createAutoFillAssociation(association(secret: "aaaa", host: "github.com"))
        storage.createAutoFillAssociation(association(secret: "aaaa", host: "example.com"))
        storage.createAutoFillAssociation(kept)

        interactor.removeAssociations(for: "aaaa")
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(storage.associations.map(\.id), [kept.id])
        XCTAssertEqual(identityStore.replaced.last, [
            AutoFillIdentity(host: "gitlab.com", label: "Name", recordIdentifier: kept.id.uuidString)
        ])
    }

    // MARK: - PIN bypass

    func testSetPINBypassIgnoredWhenNotAllowed() {
        storage.isPINSet = false
        XCTAssertFalse(interactor.canBypassPIN)

        interactor.setPINBypassEnabled(true)

        XCTAssertFalse(interactor.isPINBypassEnabled)
        XCTAssertFalse(storage.isAutoFillPINBypassEnabled)
    }

    func testSetPINBypassWhenPINSet() {
        storage.isPINSet = true
        XCTAssertTrue(interactor.canBypassPIN)

        interactor.setPINBypassEnabled(true)
        XCTAssertTrue(interactor.isPINBypassEnabled)

        storage.isPINSet = false
        interactor.setPINBypassEnabled(false)
        XCTAssertFalse(interactor.isPINBypassEnabled)
    }

    func testPasscodeRequiredDisablesBypass() {
        storage.isPINSet = true
        interactor.setPINBypassEnabled(true)
        XCTAssertTrue(interactor.isPINBypassEnabled)

        // Before any apply() has reset the stored flag
        storage.mdmIsPasscodeRequried = true

        XCTAssertFalse(interactor.canBypassPIN)
        XCTAssertFalse(interactor.isPINBypassEnabled)
        interactor.setPINBypassEnabled(true)
        XCTAssertFalse(interactor.isPINBypassEnabled)
    }

    // MARK: - Blocking

    func testBlockedReconcileClearsIdentityStore() async {
        storage.services = [service("aaaa")]
        storage.createAutoFillAssociation(association(secret: "aaaa", host: "github.com"))
        storage.mdmIsAutoFillBlocked = true
        XCTAssertTrue(interactor.isBlocked)

        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(identityStore.calls, [.removeAll])
        XCTAssertEqual(storage.associations.count, 1)
    }

    func testUnblockedReconcileRestoresIdentityStore() async {
        storage.services = [service("aaaa")]
        let stored = association(secret: "aaaa", host: "github.com")
        storage.createAutoFillAssociation(stored)
        storage.mdmIsAutoFillBlocked = true
        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        storage.mdmIsAutoFillBlocked = false
        interactor.reconcile()
        await interactor.waitForPendingReconcile()

        XCTAssertEqual(identityStore.calls, [.removeAll, .isEnabled, .replaceAll])
        XCTAssertEqual(identityStore.replaced.last, [
            AutoFillIdentity(host: "github.com", label: "Name", recordIdentifier: stored.id.uuidString)
        ])
    }

    // MARK: - Trashing

    func testTrashingRemovesAssociations() {
        let repository = TrashingServiceStoringFake()
        let autoFill = AutoFillInteractingFake()
        let trashing = TrashingServiceInteractor(
            mainRepository: repository,
            webExtensionAuthInteractor: WebExtensionAuthInteractingFake(),
            autoFillInteractor: autoFill
        )
        let service = serviceData(secret: "AAAA")
        repository.trashed = [serviceData(secret: "BBBB")]

        trashing.trashService(service)
        trashing.deleteService(service)
        trashing.deleteService(for: "BBBB")
        trashing.untrashService(service)
        trashing.untrashService(for: "BBBB")

        XCTAssertEqual(autoFill.removedForSecrets, ["AAAA", "AAAA", "BBBB"])
    }
}

// MARK: - Helpers

private extension AutoFillInteractorTests {
    func association(secret: String, host: String) -> AutoFillAssociation {
        AutoFillAssociation(id: UUID(), secret: secret, host: host, createdAt: Date(timeIntervalSince1970: 0))
    }

    func service(
        _ secret: String,
        name: String = "Name",
        account: String? = nil,
        tokenType: TokenType = .totp
    ) -> AutoFillService {
        AutoFillService(
            secret: secret,
            name: name,
            account: account,
            issuer: nil,
            serviceTypeID: nil,
            iconType: .brand,
            iconTypeID: IconTypeID(),
            labelTitle: "NA",
            labelColor: .default,
            period: .period30,
            digits: .digits6,
            algorithm: .SHA1,
            tokenType: tokenType
        )
    }

    func serviceData(secret: String) -> ServiceData {
        ServiceData(
            name: "Name",
            secret: secret,
            serviceTypeID: nil,
            additionalInfo: nil,
            rawIssuer: nil,
            modifiedAt: Date(timeIntervalSince1970: 0),
            createdAt: Date(timeIntervalSince1970: 0),
            tokenPeriod: .period30,
            tokenLength: .digits6,
            badgeColor: nil,
            iconType: .label,
            iconTypeID: IconTypeID(),
            labelColor: .default,
            labelTitle: "NA",
            algorithm: .SHA1,
            isTrashed: false,
            trashingDate: nil,
            counter: nil,
            tokenType: .totp,
            source: .manual,
            otpAuth: nil,
            order: nil,
            sectionID: nil
        )
    }
}

private final class AutoFillIdentityStoreFake: AutoFillIdentityStoring {
    enum Call: Equatable {
        case isEnabled
        case replaceAll
        case save
        case removeAll
    }

    var enabled = true
    /// Seconds each subsequent `replaceAll` takes
    var replaceDelays: [TimeInterval] = []
    var onReplaceStart: (() -> Void)?
    private(set) var calls: [Call] = []
    /// Lists in the order the calls started
    private(set) var replaced: [[AutoFillIdentity]] = []
    /// Lists in the order the calls finished
    private(set) var finished: [[AutoFillIdentity]] = []

    func isEnabled() async -> Bool {
        calls.append(.isEnabled)
        return enabled
    }

    func replaceAll(with identities: [AutoFillIdentity]) async {
        calls.append(.replaceAll)
        replaced.append(identities)
        onReplaceStart?()
        if !replaceDelays.isEmpty {
            let delay = replaceDelays.removeFirst()
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
        finished.append(identities)
    }

    func save(_ identities: [AutoFillIdentity]) async {
        calls.append(.save)
    }

    func removeAll() async {
        calls.append(.removeAll)
    }
}

private final class TrashingServiceStoringFake: TrashingServiceStoring {
    var trashed: [ServiceData] = []

    func trashService(_ serviceData: ServiceData) {}
    func untrashService(_ serviceData: ServiceData) {}
    func listTrashedServices() -> [ServiceData] { trashed }
    func trashedService(for secret: String) -> ServiceData? { trashed.first { $0.secret == secret } }
    func deleteService(_ serviceData: ServiceData) {}
    func synchronizeBackup() {}
}

private final class WebExtensionAuthInteractingFake: WebExtensionAuthInteracting {
    func listAwaitingAuthRequests(
        completion: @escaping (Result<[WebExtensionAwaitingAuth], WebExtensionAwaitingAuthError>) -> Void
    ) {}
    func pairing(for domain: String, extensionID: ExtensionID) -> PairedAuthRequest? { nil }
    func pairings(for secret: String) -> [PairedAuthRequest] { [] }
    func delete(pairing: PairedAuthRequest) {}
    func deleteAll(for secret: String) {}
    func updateUsage(for pairing: PairedAuthRequest) {}
    func saveAuthPairing(for domain: String, extensionID: ExtensionID, secret: String) {}
    func authorize(
        tokenRequestID: String,
        token: String,
        extensionID: ExtensionID,
        completion: @escaping (Result<Void, WebExtensionAuthorizeError>) -> Void
    ) {}
    func addIgnoredTokenRequestIDs(_ id: String) {}
    func ignoredTokenRequestIDs() -> [String] { [] }
}
