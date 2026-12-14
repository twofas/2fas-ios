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

final class AutoFillInboxTests: XCTestCase {
    private final class NoKeyCipher: LocalStorageCipher {
        var state: LocalStorageCipherState { stateValue }
        private let stateValue: LocalStorageCipherState
        private let error: LocalStorageCipherError
        init(state: LocalStorageCipherState = .noKey, error: LocalStorageCipherError = .noKey) {
            stateValue = state
            self.error = error
        }
        func seal(_ plaintext: Data, associatedData: Data) throws -> Data { throw error }
        func open(_ sealed: Data, associatedData: Data) throws -> Data { throw error }
        func lookupHash(for value: String, context: String) throws -> Data { throw error }
        func prepareForWriting() throws { throw error }
    }

    private var directory: URL!
    private var cipher: LocalStorageCipherCore!
    private var inbox: AutoFillInbox!

    override func setUp() {
        super.setUp()
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("AutoFillInboxTests-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        cipher = LocalStorageCipherCore(dataKey: SymmetricKey(size: .bits256))
        inbox = AutoFillInbox(cipher: cipher, directory: directory)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
        inbox = nil
        cipher = nil
        super.tearDown()
    }

    private var fileURL: URL { directory.appendingPathComponent("AutoFillInbox.sealed") }

    private func association(secret: String = "SECRET", host: String = "example.com") -> AutoFillAssociation {
        AutoFillAssociation(
            id: UUID(),
            secret: secret,
            host: host,
            createdAt: Date(timeIntervalSince1970: 1_700_000_000)
        )
    }

    func testAppendThenRead() throws {
        let first = association(host: "a.example.com")
        let second = association(host: "b.example.com")
        try inbox.append(first)
        try inbox.append(second)
        XCTAssertEqual(inbox.read(), [first, second])
    }

    func testAppendSkipsDuplicatePair() throws {
        let first = association(secret: "ABCDEF", host: "example.com")
        try inbox.append(first)
        try inbox.append(association(secret: "abcdef", host: "example.com"))
        try inbox.append(association(secret: "ABCDEF", host: "other.com"))
        let result = inbox.read()
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result.first, first)
    }

    func testReadWithOtherKeyReturnsEmptyAndDeletesFile() throws {
        try inbox.append(association())
        let other = AutoFillInbox(
            cipher: LocalStorageCipherCore(dataKey: SymmetricKey(size: .bits256)),
            directory: directory
        )
        XCTAssertEqual(other.read(), [])
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testCorruptedFileReturnsEmptyAndDeletesFile() throws {
        try Data((0..<64).map { _ in UInt8.random(in: 0...255) }).write(to: fileURL)
        XCTAssertEqual(inbox.read(), [])
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testFileDoesNotContainPlaintextHost() throws {
        try inbox.append(association(host: "secret-host.example.com"))
        let bytes = try Data(contentsOf: fileURL)
        XCTAssertNil(bytes.range(of: Data("secret-host".utf8)))
    }

    func testConcurrentAppendsKeepAllEntries() throws {
        let second = AutoFillInbox(cipher: cipher, directory: directory)
        let group = DispatchGroup()
        let queueA = DispatchQueue(label: "inbox.a", attributes: .concurrent)
        let queueB = DispatchQueue(label: "inbox.b", attributes: .concurrent)
        for index in 0..<50 {
            queueA.async(group: group) {
                try? self.inbox.append(self.association(host: "a\(index).example.com"))
            }
            queueB.async(group: group) {
                try? second.append(self.association(host: "b\(index).example.com"))
            }
        }
        XCTAssertEqual(group.wait(timeout: .now() + 60), .success)
        XCTAssertEqual(inbox.read().count, 100)
    }

    func testAppendThrowsWithoutKey() {
        let noKey = AutoFillInbox(cipher: NoKeyCipher(), directory: directory)
        XCTAssertThrowsError(try noKey.append(association()))
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    private func writeTwoEntries() throws -> [AutoFillAssociation] {
        let entries = [association(host: "a.example.com"), association(host: "b.example.com")]
        try entries.forEach { try inbox.append($0) }
        return entries
    }

    func testAppendWithoutKeyKeepsExistingEntries() throws {
        let entries = try writeTwoEntries()
        let noKey = AutoFillInbox(cipher: NoKeyCipher(), directory: directory)
        XCTAssertThrowsError(try noKey.append(association(host: "c.example.com")))
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))
        XCTAssertEqual(inbox.read(), entries)
    }

    func testReadWithoutKeyKeepsFile() throws {
        let entries = try writeTwoEntries()
        let noKey = AutoFillInbox(cipher: NoKeyCipher(), directory: directory)
        XCTAssertEqual(noKey.read(), [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))
        XCTAssertEqual(inbox.read(), entries)
    }

    func testReadWithKeyUnavailableKeepsFile() throws {
        let entries = try writeTwoEntries()
        let unavailable = AutoFillInbox(
            cipher: NoKeyCipher(state: .keyUnavailable, error: .keyUnavailable),
            directory: directory
        )
        XCTAssertEqual(unavailable.read(), [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))
        XCTAssertEqual(inbox.read(), entries)
    }

    func testRemoveKeepsEntriesAppendedAfterRead() throws {
        try inbox.append(association(host: "a.example.com"))
        try inbox.append(association(host: "b.example.com"))
        let batch = inbox.read()
        let late = association(host: "c.example.com")
        try inbox.append(late)
        inbox.remove(batch)
        XCTAssertEqual(inbox.read(), [late])
    }

    func testRemoveAllDeletesFile() throws {
        let entries = try writeTwoEntries()
        inbox.remove(entries)
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testRemoveUnknownIdsIsNoOp() throws {
        let entries = try writeTwoEntries()
        inbox.remove([association(host: "z.example.com")])
        XCTAssertEqual(inbox.read(), entries)
    }
}
