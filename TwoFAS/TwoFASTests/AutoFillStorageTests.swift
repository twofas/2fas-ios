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
import CoreData
@testable import Common
@testable import Protection
@testable import Storage

final class AutoFillStorageTests: XCTestCase {
    private let secretOne = "AUTOFILLSECRETONE"
    private let secretTwo = "AUTOFILLSECRETTWO"

    private var directory: URL!
    private var storage: Storage!

    private var repo: StorageRepository { storage.storageRepository }
    private var context: NSManagedObjectContext { storage.coreDataStack.context }

    override func setUp() {
        super.setUp()
        directory = makeTemporaryDirectory()
        storage = makeStorage(cipher: makeTestCipher())
    }

    override func tearDown() {
        if let storage {
            closeStores(of: storage.coreDataStack)
        }
        storage = nil
        try? FileManager.default.removeItem(at: directory)
        directory = nil
        super.tearDown()
    }

    // MARK: - Associations

    func testCreateListRemove() {
        let a = association(secretOne, "github.com", at: 1)
        let b = association(secretOne, "gitlab.com", at: 2)
        let c = association(secretTwo, "github.com", at: 3)
        // Not in the order of hosts
        [b, c, a].forEach { repo.createAutoFillAssociation($0) }
        context.reset()

        XCTAssertEqual(repo.listAutoFillAssociations(for: secretOne), [a, b])
        XCTAssertEqual(repo.listAutoFillAssociations(for: secretOne.lowercased()), [a, b])
        XCTAssertEqual(repo.listAllAutoFillAssociations().count, 3)

        repo.removeAutoFillAssociation(id: a.id)
        XCTAssertEqual(repo.listAllAutoFillAssociations().count, 2)
        XCTAssertEqual(repo.listAutoFillAssociations(for: secretOne), [b])

        repo.removeAutoFillAssociations(for: secretOne)
        XCTAssertEqual(repo.listAllAutoFillAssociations(), [c])
    }

    func testDuplicatePairIsIgnored() {
        let first = association(secretOne, "github.com", at: 1)
        repo.createAutoFillAssociation(first)
        repo.createAutoFillAssociation(association(secretOne, "github.com", at: 2))

        XCTAssertEqual(repo.listAllAutoFillAssociations(), [first])
        context.reset()
        XCTAssertEqual(repo.listAllAutoFillAssociations().map(\.id), [first.id])
    }

    func testHostIsNotStoredInPlaintext() {
        repo.createAutoFillAssociation(association(secretOne, "github.com", at: 1))
        storage.save()

        let bytes = rawStoreBytes(name: Storage.storeName, in: directory)
        XCTAssertFalse(bytes.isEmpty)
        XCTAssertNil(bytes.range(of: Data("github.com".utf8)))
        XCTAssertNil(bytes.range(of: Data(secretOne.utf8)))
    }

    func testUnreadableWithOtherKey() {
        repo.createAutoFillAssociation(association(secretOne, "github.com", at: 1))

        reopenStorage(cipher: makeTestCipher())

        XCTAssertTrue(repo.listAllAutoFillAssociations().isEmpty)
        XCTAssertTrue(repo.listAutoFillAssociations(for: secretOne).isEmpty)
    }

    func testResetRemovesAssociations() throws {
        repo.createAutoFillAssociation(association(secretOne, "github.com", at: 1))
        repo.createAutoFillAssociation(association(secretTwo, "gitlab.com", at: 2))

        storage.reset()

        XCTAssertTrue(repo.listAllAutoFillAssociations().isEmpty)
        XCTAssertEqual(try rawAssociationCount(), 0)
    }

    // MARK: - Another process

    /// The extension keeps its store open between requests while the app changes the data
    func testRefreshShowsChangesSavedByAnotherStack() throws {
        let cipher = makeTestCipher()
        reopenStorage(cipher: cipher)
        addService(name: "Old", secret: "AAAA")
        storage.save()
        let reader = Storage(
            storeDirectory: directory,
            readOnly: true,
            initializeLogStorage: false,
            cipher: cipher,
            allowsMigration: false,
            logError: nil
        )
        defer { closeStores(of: reader.coreDataStack) }
        XCTAssertEqual(reader.autoFillService.service(for: "AAAA")?.name, "Old")

        repo.updateService(
            try XCTUnwrap(repo.findService(for: "AAAA")),
            name: "New",
            additionalInfo: nil,
            badgeColor: nil,
            iconType: .label,
            iconTypeID: .default,
            labelColor: .default,
            labelTitle: "NE",
            counter: nil
        )
        storage.save()
        reader.refreshObjects()

        XCTAssertEqual(reader.autoFillService.service(for: "AAAA")?.name, "New")
        XCTAssertEqual(reader.autoFillService.listAll(search: nil, sort: .az).flatMap(\.services).map(\.name), ["New"])
    }

    // MARK: - Orphans

    func testRemoveOrphanedAssociations() throws {
        addService(name: "Live", secret: "LIVE")
        addService(name: "Steam", secret: "STEAM", tokenType: .steam)
        addService(name: "Trashed", secret: "TRASHED")
        addService(name: "HOTP", secret: "HOTP", tokenType: .hotp)
        _ = repo.trashService(try XCTUnwrap(repo.findService(for: "TRASHED")))
        let live = association("live", "github.com", at: 1)
        let steam = association("STEAM", "steampowered.com", at: 2)
        [
            live,
            steam,
            association("TRASHED", "gitlab.com", at: 3),
            association("MISSING", "bitbucket.org", at: 4),
            association("HOTP", "example.com", at: 5)
        ].forEach { repo.createAutoFillAssociation($0) }
        storage.save()
        context.reset()

        XCTAssertEqual(repo.removeOrphanedAutoFillAssociations(), 3)

        XCTAssertEqual(repo.listAllAutoFillAssociations().map(\.id), [live.id, steam.id])
        context.reset()
        XCTAssertEqual(try rawAssociationCount(), 2)
        XCTAssertEqual(repo.removeOrphanedAutoFillAssociations(), 0)
    }

    func testRemoveOrphanedKeepsAssociationsOfUnreadableService() throws {
        addService(name: "Live", secret: "LIVE")
        repo.createAutoFillAssociation(association("LIVE", "github.com", at: 1))
        // The service's content can't be opened any more, its row with the secret's hash is still there
        let entity = try XCTUnwrap(context.fetch(NSFetchRequest<ServiceEntity>(entityName: "ServiceEntity")).first)
        entity.encryptedContent = Data([0, 1, 2])
        storage.save()
        context.reset()
        XCTAssertNil(storage.autoFillService.service(for: "LIVE"))

        XCTAssertEqual(repo.removeOrphanedAutoFillAssociations(), 0)
        XCTAssertEqual(try rawAssociationCount(), 1)
    }

    func testRemoveOrphanedKeepsUnreadableAssociations() throws {
        repo.createAutoFillAssociation(association("MISSING", "github.com", at: 1))

        reopenStorage(cipher: makeTestCipher())

        XCTAssertEqual(repo.removeOrphanedAutoFillAssociations(), 0)
        XCTAssertEqual(try rawAssociationCount(), 1)
    }

    // MARK: - Services

    func testAutoFillServiceListing() throws {
        let sectionID = repo.createSection(with: "Work")
        // Inserted out of the alphabetical order
        addService(name: "S", secret: "SSSS", tokenType: .steam)
        addService(name: "z", secret: "ZZZZ", sectionID: sectionID)
        addService(name: "B", secret: "BBBB", additionalInfo: "b@example.com", rawIssuer: "IssuerB")
        addService(name: "a", secret: "AAAA", sectionID: sectionID)
        addService(name: "H", secret: "HHHH", tokenType: .hotp)
        addService(name: "T", secret: "TTTT")
        _ = repo.trashService(try XCTUnwrap(repo.findService(for: "TTTT")))
        context.reset()

        let all = storage.autoFillService.listAll(search: nil, sort: .az)
        let names = all.flatMap(\.services).map(\.name)
        XCTAssertEqual(Set(names), ["a", "z", "B", "S"])
        XCTAssertEqual(all.count, 2)
        XCTAssertNil(all.first?.name)
        XCTAssertEqual(all.first?.services.map(\.name), ["B", "S"])
        XCTAssertEqual(all[safe: 1]?.name, "Work")
        XCTAssertEqual(all[safe: 1]?.services.map(\.secret), ["AAAA", "ZZZZ"])

        let za = storage.autoFillService.listAll(search: nil, sort: .za)
        XCTAssertEqual(za.first?.services.map(\.name), ["S", "B"])
        XCTAssertEqual(za[safe: 1]?.services.map(\.name), ["z", "a"])

        let manual = storage.autoFillService.listAll(search: nil, sort: .manual)
        XCTAssertEqual(manual.first?.services.map(\.name), ["S", "B"])
        XCTAssertEqual(manual[safe: 1]?.services.map(\.name), ["z", "a"])

        // Only the name and the account are searched, not the section
        let bySection = storage.autoFillService.listAll(search: "wor", sort: .az)
        XCTAssertTrue(bySection.flatMap(\.services).isEmpty)
        XCTAssertTrue(bySection.isEmpty)
        let byAccount = storage.autoFillService.listAll(search: "B@EXAMPLE", sort: .az)
        XCTAssertEqual(byAccount.flatMap(\.services).map(\.secret), ["BBBB"])

        XCTAssertNil(storage.autoFillService.service(for: "HHHH"))
        XCTAssertNil(storage.autoFillService.service(for: "TTTT"))
        XCTAssertNil(storage.autoFillService.service(for: "MISSING"))
        let service = try XCTUnwrap(storage.autoFillService.service(for: "bbbb"))
        XCTAssertEqual(service.issuer, repo.findService(for: "BBBB")?.rawIssuer)
        XCTAssertEqual(service.issuer, "IssuerB")
        XCTAssertEqual(service.account, "b@example.com")
        XCTAssertEqual(service.secret, "BBBB")
        XCTAssertEqual(service.tokenType, .totp)
        XCTAssertEqual(storage.autoFillService.service(for: "SSSS")?.tokenType, .steam)
    }

    // MARK: - Helpers

    private func association(_ secret: String, _ host: String, at time: TimeInterval) -> AutoFillAssociation {
        AutoFillAssociation(
            id: UUID(),
            secret: secret,
            host: host,
            createdAt: Date(timeIntervalSinceReferenceDate: 700_000_000 + time)
        )
    }

    private func reopenStorage(cipher: LocalStorageCipher) {
        closeStores(of: storage.coreDataStack)
        storage = makeStorage(cipher: cipher)
    }

    private func makeStorage(cipher: LocalStorageCipher) -> Storage {
        Storage(
            storeDirectory: directory,
            initializeLogStorage: false,
            cipher: cipher,
            allowsMigration: true,
            logError: nil
        )
    }

    private func rawAssociationCount() throws -> Int {
        try context.count(for: NSFetchRequest<NSFetchRequestResult>(entityName: "AutoFillAssociationEntity"))
    }

    private func addService(
        name: String,
        secret: String,
        additionalInfo: String? = nil,
        rawIssuer: String? = nil,
        tokenType: TokenType = .totp,
        sectionID: SectionID? = nil
    ) {
        _ = repo.addService(
            name: name,
            secret: secret,
            serviceTypeID: nil,
            additionalInfo: additionalInfo,
            rawIssuer: rawIssuer,
            otpAuth: nil,
            tokenPeriod: .period30,
            tokenLength: .digits6,
            badgeColor: nil,
            iconType: .label,
            iconTypeID: .default,
            labelColor: .default,
            labelTitle: "SE",
            algorithm: .SHA1,
            counter: tokenType == .hotp ? 0 : nil,
            tokenType: tokenType,
            sectionID: sectionID,
            source: .manual
        )
    }
}
