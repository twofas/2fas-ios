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
@testable import Sync

final class ExchangeFileV5Tests: XCTestCase {
    private let groupID = "5C2B0A0E-3E61-4B7C-9B0C-7B1E8F0C1D11"
    private let date = Date(timeIntervalSince1970: 1_796_256_000.123)

    // MARK: - Writing

    func testPlainFileLeavesOutFieldsWithoutValue() throws {
        let encoded = try XCTUnwrap(encode(tree(), password: nil))
        let json = try jsonObject(encoded)

        XCTAssertFalse(try XCTUnwrap(String(data: encoded, encoding: .utf8)).contains("null"))
        XCTAssertEqual(Set(json.keys), ["metadata", "data"])

        let metadata = try XCTUnwrap(json["metadata"] as? [String: Any])
        XCTAssertEqual(
            Set(metadata.keys),
            ["schemaVersion", "appOrigin", "appVersionCode", "appVersionName", "updatedAt"]
        )
        XCTAssertEqual(metadata["schemaVersion"] as? Int, 5)
        XCTAssertEqual(metadata["appOrigin"] as? String, "ios")
        XCTAssertEqual(metadata["appVersionCode"] as? Int, 60006)
        XCTAssertEqual(metadata["appVersionName"] as? String, "6.0.6")
        XCTAssertEqual(metadata["updatedAt"] as? Int64, 1_796_256_000_123)

        let data = try XCTUnwrap(json["data"] as? [String: Any])
        XCTAssertEqual(Set(data.keys), ["services", "groups"])

        let services = try XCTUnwrap(data["services"] as? [[String: Any]])
        let full = try XCTUnwrap(services.first)
        XCTAssertEqual(
            Set(full.keys),
            ["name", "secret", "serviceTypeID", "order", "otp", "updatedAt", "badge", "icon", "groupId"]
        )
        let fullOtp = try XCTUnwrap(full["otp"] as? [String: Any])
        XCTAssertEqual(
            Set(fullOtp.keys),
            ["account", "issuer", "digits", "period", "algorithm", "tokenType", "source", "link"]
        )
        XCTAssertEqual(fullOtp["source"] as? String, "Link")
        XCTAssertEqual(Set(try XCTUnwrap(full["icon"] as? [String: Any]).keys), ["selected", "label", "iconCollection"])

        let bare = try XCTUnwrap(services.last)
        XCTAssertEqual(Set(bare.keys), ["name", "secret", "order", "otp", "updatedAt", "icon"])
        XCTAssertEqual(Set(try XCTUnwrap(bare["otp"] as? [String: Any]).keys), ["source"])
        XCTAssertEqual((bare["otp"] as? [String: Any])?["source"] as? String, "Manual")
        XCTAssertEqual(Set(try XCTUnwrap(bare["icon"] as? [String: Any]).keys), ["selected", "iconCollection"])

        let group = try XCTUnwrap((data["groups"] as? [[String: Any]])?.first)
        XCTAssertEqual(Set(group.keys), ["id", "name", "isExpanded", "updatedAt"])
        XCTAssertEqual(group["updatedAt"] as? Int64, 1_796_240_000_000)
    }

    func testLinkIsWrittenWithoutEscapedSlashes() throws {
        let text = try XCTUnwrap(String(data: try XCTUnwrap(encode(tree(), password: nil)), encoding: .utf8))
        XCTAssertTrue(text.contains("otpauth://totp/Example"))
    }

    func testEncryptedFileKeepsOnlyMetadataReadable() throws {
        let encoded = try XCTUnwrap(encode(tree(), password: "correct horse"))
        let json = try jsonObject(encoded)

        XCTAssertEqual(Set(json.keys), ["metadata", "encryptedData"])
        let text = try XCTUnwrap(String(data: encoded, encoding: .utf8))
        XCTAssertFalse(text.contains("JBSWY3DPEHPK3PXP"))
        XCTAssertFalse(text.contains("Work"))
        XCTAssertFalse(text.contains(groupID))

        let encryption = try XCTUnwrap((json["metadata"] as? [String: Any])?["encryption"] as? [String: Any])
        XCTAssertEqual(encryption["cipher"] as? String, "aes-256-gcm")
        let kdf = try XCTUnwrap(encryption["kdf"] as? [String: Any])
        XCTAssertEqual(kdf["algorithm"] as? String, "argon2id")
        XCTAssertEqual(kdf["version"] as? Int, 19)
        XCTAssertEqual(kdf["iterations"] as? Int, 3)
        XCTAssertEqual(kdf["memoryKiB"] as? Int, 65536)
        XCTAssertEqual(kdf["parallelism"] as? Int, 4)
        XCTAssertEqual(kdf["keyLength"] as? Int, 32)
        XCTAssertEqual(Data(base64Encoded: try XCTUnwrap(encryption["salt"] as? String))?.count, 16)
        XCTAssertEqual(Data(base64Encoded: try XCTUnwrap(encryption["nonce"] as? String))?.count, 12)
    }

    func testEveryExportUsesNewSaltAndNonce() throws {
        let first = try decode(try XCTUnwrap(encode(tree(), password: "correct horse")))
        let second = try decode(try XCTUnwrap(encode(tree(), password: "correct horse")))

        XCTAssertNotEqual(first.metadata.encryption?.salt, second.metadata.encryption?.salt)
        XCTAssertNotEqual(first.metadata.encryption?.nonce, second.metadata.encryption?.nonce)
        XCTAssertNotEqual(first.encryptedData, second.encryptedData)
    }

    // MARK: - Reading

    func testEncryptedFileOpensWithItsPassword() throws {
        let file = try decode(try XCTUnwrap(encode(tree(), password: "correct horse")))
        XCTAssertTrue(file.isEncrypted)
        XCTAssertNil(file.data)

        guard case .success(let opened) = ExchangeFileV5.decrypt(file, password: "correct horse") else {
            return XCTFail("The file should open")
        }
        XCTAssertEqual(opened.services.map(\.secret), ["JBSWY3DPEHPK3PXP", "GEZDGNBVGY3TQOJQ"])
        XCTAssertEqual(opened.services.first?.groupId, groupID)
        XCTAssertEqual(opened.services.first?.updatedAt, 1_796_250_000_000)
        XCTAssertEqual(opened.groups.map(\.name), ["Work"])
        XCTAssertNil(opened.deleted)
    }

    func testWrongPasswordIsReported() throws {
        let file = try decode(try XCTUnwrap(encode(tree(), password: "correct horse")))

        guard case .wrongPassword = ExchangeFileV5.decrypt(file, password: "correct horsf") else {
            return XCTFail("A wrong password has to be told apart")
        }
    }

    func testChangedCiphertextDoesNotOpen() throws {
        var json = try jsonObject(try XCTUnwrap(encode(tree(), password: "correct horse")))
        var sealed = try XCTUnwrap(Data(base64Encoded: try XCTUnwrap(json["encryptedData"] as? String)))
        sealed[sealed.startIndex] ^= 0x01
        json["encryptedData"] = sealed.base64EncodedString()
        let file = try decode(try JSONSerialization.data(withJSONObject: json))

        guard case .wrongPassword = ExchangeFileV5.decrypt(file, password: "correct horse") else {
            return XCTFail("A changed file must not open")
        }
    }

    func testParametersOutsideAcceptedRangesAreRefusedBeforeDerivingTheKey() throws {
        var json = try jsonObject(try XCTUnwrap(encode(tree(), password: "correct horse")))
        var metadata = try XCTUnwrap(json["metadata"] as? [String: Any])
        var encryption = try XCTUnwrap(metadata["encryption"] as? [String: Any])
        var kdf = try XCTUnwrap(encryption["kdf"] as? [String: Any])
        kdf["memoryKiB"] = 8 * 1024 * 1024
        encryption["kdf"] = kdf
        metadata["encryption"] = encryption
        json["metadata"] = metadata
        let file = try decode(try JSONSerialization.data(withJSONObject: json))

        guard case .cantReadFile = ExchangeFileV5.decrypt(file, password: "correct horse") else {
            return XCTFail("Parameters forcing huge memory use have to be refused")
        }
    }

    func testCiphertextIsBoundToSchemaVersion() throws {
        let key = SymmetricKey(size: .bits256)
        let nonce = ExchangeFileV5Cipher.randomBytes(count: ExchangeFileV5Cipher.nonceLength)
        let sealed = try XCTUnwrap(
            ExchangeFileV5Cipher.seal(Data("data".utf8), key: key, nonce: nonce, schemaVersion: 5)
        )

        XCTAssertEqual(sealed.count, 4 + ExchangeFileV5Cipher.tagLength)
        XCTAssertEqual(
            ExchangeFileV5Cipher.open(sealed, key: key, nonce: nonce, schemaVersion: 5),
            Data("data".utf8)
        )
        XCTAssertNil(ExchangeFileV5Cipher.open(sealed, key: key, nonce: nonce, schemaVersion: 6))
        XCTAssertEqual(ExchangeFileV5Cipher.associatedData(schemaVersion: 5), Data("2fas.exchange.v5".utf8))
    }

    /// Reference value from another implementation (OpenSSL 3.6, `openssl kdf ... ARGON2ID`)
    func testKeyDerivationMatchesReferenceImplementation() throws {
        let salt = Data((0..<16).map { UInt8($0) })
        let key = try XCTUnwrap(ExchangeFileKeyDerivation.deriveKey(for: "password", parameters: .current, salt: salt))

        XCTAssertEqual(
            key.withUnsafeBytes { Data($0) }.map { String(format: "%02x", $0) }.joined(),
            "bd4ace85c295fb38d844e16771a9e43925282ac982c8656be55a2ef6cf20fd58"
        )
    }

    func testPasswordIsNormalizedBeforeDerivingTheKey() throws {
        let salt = Data(repeating: 7, count: 16)
        let parameters = ExchangeKDFParameters(
            algorithm: ExchangeKDFParameters.argon2id,
            version: ExchangeKDFParameters.argon2Version13,
            iterations: 1,
            memoryKiB: 8 * 1024,
            parallelism: 1,
            keyLength: 32
        )
        // U+FB01 (ligature) decomposes to "fi" in NFKD
        let ligature = try XCTUnwrap(
            ExchangeFileKeyDerivation.deriveKey(for: "\u{FB01}le", parameters: parameters, salt: salt)
        )
        let plain = try XCTUnwrap(
            ExchangeFileKeyDerivation.deriveKey(for: "file", parameters: parameters, salt: salt)
        )

        XCTAssertEqual(ligature, plain)
    }

    func testReaderTakesNullForMissingFieldAndIgnoresUnknownOnes() throws {
        let text = """
        {
          "futureField": 1,
          "metadata": { "schemaVersion": 5, "somethingNew": true, "encryption": null, "deviceId": null },
          "encryptedData": null,
          "data": {
            "services": [
              {
                "name": "Example",
                "secret": "JBSWY3DPEHPK3PXP",
                "order": { "position": 0 },
                "createdAt": 1790000000000,
                "badge": null,
                "otp": { "extra": [], "counter": null },
                "updatedAt": 1796250000000,
                "icon": { "iconCollection": { "id": "A5B3FB65-4EC5-43E6-8EC1-49E24CA9E7AD" } }
              }
            ],
            "groups": []
          }
        }
        """
        let file = try decode(Data(text.utf8))

        XCTAssertFalse(file.isEncrypted)
        let service = try XCTUnwrap(file.data?.services.first)
        XCTAssertNil(service.serviceTypeID)
        XCTAssertNil(service.otp.source)
        XCTAssertNil(service.icon.selected)
        XCTAssertNil(service.badge)
        XCTAssertNil(service.groupId)
        XCTAssertNil(service.otp.digits)
        XCTAssertNil(service.icon.label)
        XCTAssertNil(file.data?.deleted)
    }

    func testNewerSchemaIsRecognisedWhateverItLooksLike() throws {
        let text = #"{ "metadata": { "schemaVersion": 6 }, "vaults": [ { "anything": 1 } ] }"#
        let file = try decode(Data(text.utf8))

        XCTAssertEqual(ExchangeDataFormat.twoFASV5(file).schemaVersion, 6)
    }

    func testFileWithBothOrNeitherOfDataAndEncryptedDataIsInvalid() throws {
        let neither = #"{ "metadata": { "schemaVersion": 5 }, "data": null, "encryptedData": null }"#
        XCTAssertThrowsError(try decode(Data(neither.utf8)))

        var both = try jsonObject(try XCTUnwrap(encode(tree(), password: nil)))
        both["encryptedData"] = "AAAA"
        XCTAssertThrowsError(try decode(try JSONSerialization.data(withJSONObject: both)))

        var encryptedWithoutParameters = try jsonObject(try XCTUnwrap(encode(tree(), password: "correct horse")))
        var metadata = try XCTUnwrap(encryptedWithoutParameters["metadata"] as? [String: Any])
        metadata["encryption"] = NSNull()
        encryptedWithoutParameters["metadata"] = metadata
        XCTAssertThrowsError(try decode(try JSONSerialization.data(withJSONObject: encryptedWithoutParameters)))
    }

    func testOlderFormatIsNotTakenForSchema5() {
        let text = #"{ "schemaVersion": 4, "appOrigin": "ios", "services": [], "groups": [] }"#
        XCTAssertThrowsError(try decode(Data(text.utf8)))
    }

    func testUnreadableDeletionRecordsDoNotMakeTheFileUnreadable() throws {
        var json = try jsonObject(try XCTUnwrap(encode(tree(), password: nil)))
        var data = try XCTUnwrap(json["data"] as? [String: Any])
        data["deleted"] = [["type": "something", "when": "yesterday"]]
        json["data"] = data
        let file = try decode(try JSONSerialization.data(withJSONObject: json))

        XCTAssertEqual(file.data?.services.count, 2)
        XCTAssertNil(file.data?.deleted)
    }

    // MARK: - Enumerated values

    func testEnumeratedValuesAreReadWhateverTheirCase() {
        XCTAssertEqual(ServiceSource(exchangeValue: "Manual"), .manual)
        XCTAssertEqual(ServiceSource(exchangeValue: "manual"), .manual)
        XCTAssertEqual(ServiceSource(exchangeValue: "LINK"), .link)
        XCTAssertNil(ServiceSource(exchangeValue: "scan"))
        XCTAssertNil(ServiceSource(exchangeValue: nil))

        XCTAssertEqual(ExchangeData2.IconTypeString(exchangeValue: "label"), .label)
        XCTAssertEqual(ExchangeData2.IconTypeString(exchangeValue: "ICONCOLLECTION"), .iconCollection)
        XCTAssertEqual(ExchangeData2.IconTypeString(exchangeValue: nil), .iconCollection)

        XCTAssertEqual(TintColor.fromExchangeValue("lightblue"), .lightBlue)
        XCTAssertEqual(TintColor.fromExchangeValue("LightBlue"), .lightBlue)
        XCTAssertNil(TintColor.fromExchangeValue("Magenta"))
    }

    func testServiceKeepsItsSourceAndIconKind() throws {
        let services = tree().services.map(\.legacy)

        XCTAssertEqual(services.map { ServiceSource(exchangeValue: $0.otp.source) }, [.link, .manual])
        XCTAssertEqual(services.map(\.icon.selected), [.iconCollection, .label])
    }

    func testCipherAndKeyDerivationNamesAreReadWhateverTheirCase() throws {
        var json = try jsonObject(try XCTUnwrap(encode(tree(), password: "correct horse")))
        var metadata = try XCTUnwrap(json["metadata"] as? [String: Any])
        var encryption = try XCTUnwrap(metadata["encryption"] as? [String: Any])
        var kdf = try XCTUnwrap(encryption["kdf"] as? [String: Any])
        kdf["algorithm"] = "Argon2id"
        encryption["kdf"] = kdf
        encryption["cipher"] = "AES-256-GCM"
        metadata["encryption"] = encryption
        json["metadata"] = metadata
        let file = try decode(try JSONSerialization.data(withJSONObject: json))

        guard case .success = ExchangeFileV5.decrypt(file, password: "correct horse") else {
            return XCTFail("The file should open")
        }
    }

    // MARK: - Groups

    func testGroupsComeFromTheContentInArrayOrderWithTheirDates() throws {
        let content = ExchangeData5.Tree(
            services: [],
            groups: [
                .init(
                    id: "0b7e4d1a-93b5-4b0e-8e53-6b8a2c9d1f20",
                    name: "Lowercase",
                    isExpanded: false,
                    updatedAt: 1_000
                ),
                .init(id: groupID, name: "Work", isExpanded: true, updatedAt: nil),
                .init(id: "not-a-uuid", name: "Broken", isExpanded: true, updatedAt: 1),
                .init(id: groupID.lowercased(), name: "Duplicate", isExpanded: true, updatedAt: 1)
            ],
            deleted: nil
        )
        let file = try decode(try XCTUnwrap(encode(tree(), password: "correct horse")))
        let sections = ExchangeDataFormat.twoFASV5(file).parseGroups(for: .twoFASV5(content))

        XCTAssertEqual(sections.map(\.name), ["Lowercase", "Work"])
        XCTAssertEqual(sections.map(\.sectionID), ["0B7E4D1A-93B5-4B0E-8E53-6B8A2C9D1F20", groupID])
        XCTAssertEqual(sections.first?.modificationDate, Date(timeIntervalSince1970: 1))
        XCTAssertEqual(sections.first?.creationDate, Date(timeIntervalSince1970: 1))
        XCTAssertEqual(sections.first?.isCollapsed, true)
        XCTAssertNil(sections.last?.modificationDate)
    }

    func testDatesKeepMilliseconds() {
        XCTAssertEqual(date.exchangeTimestamp, 1_796_256_000_123)
        XCTAssertEqual(Date(exchangeTimestamp: 1_796_256_000_123).exchangeTimestamp, 1_796_256_000_123)
    }
}

private extension ExchangeFileV5Tests {
    func encode(_ tree: ExchangeData5.Tree, password: String?) -> Data? {
        ExchangeFileV5.encode(tree, password: password, appVersionCode: 60006, appVersionName: "6.0.6", date: date)
    }

    func decode(_ data: Data) throws -> ExchangeData5 {
        try JSONDecoder().decode(ExchangeData5.self, from: data)
    }

    func jsonObject(_ data: Data) throws -> [String: Any] {
        try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    func tree() -> ExchangeData5.Tree {
        .init(
            services: [
                .init(
                    name: "Example",
                    secret: "JBSWY3DPEHPK3PXP",
                    serviceTypeID: "70611158-5583-4F11-8C74-F560DBBCEACD",
                    order: .init(position: 0),
                    otp: .init(
                        account: "user@example.com",
                        issuer: "Example",
                        digits: 6,
                        period: 30,
                        algorithm: "SHA1",
                        counter: nil,
                        tokenType: "TOTP",
                        source: "Link",
                        link: "otpauth://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP&issuer=Example"
                    ),
                    updatedAt: 1_796_250_000_000,
                    badge: .init(color: "Red"),
                    icon: .init(
                        selected: "IconCollection",
                        label: .init(text: "EX", backgroundColor: "Blue"),
                        iconCollection: .init(id: "A5B3FB65-4EC5-43E6-8EC1-49E24CA9E7AD")
                    ),
                    groupId: groupID
                ),
                .init(
                    name: "Bare",
                    secret: "GEZDGNBVGY3TQOJQ",
                    serviceTypeID: nil,
                    order: .init(position: 0),
                    otp: .init(
                        account: nil,
                        issuer: nil,
                        digits: nil,
                        period: nil,
                        algorithm: nil,
                        counter: nil,
                        tokenType: nil,
                        source: "Manual",
                        link: nil
                    ),
                    updatedAt: 1_796_250_000_000,
                    badge: nil,
                    icon: .init(
                        selected: "Label",
                        label: nil,
                        iconCollection: .init(id: "A5B3FB65-4EC5-43E6-8EC1-49E24CA9E7AD")
                    ),
                    groupId: nil
                )
            ],
            groups: [.init(id: groupID, name: "Work", isExpanded: true, updatedAt: 1_796_240_000_000)],
            deleted: nil
        )
    }
}
