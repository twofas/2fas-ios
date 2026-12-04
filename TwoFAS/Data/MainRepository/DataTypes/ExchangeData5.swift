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

import Foundation
import Sync

/// Writing never omits a field: one without a value is written as `null`. Reading takes a missing field for `null`
/// and ignores the unknown ones.
public struct ExchangeData5: Codable {
    public static let schemaVersion = 5
    public static let cipherName = "aes-256-gcm"

    public struct Metadata: Codable {
        public let schemaVersion: Int
        public let appOrigin: String?
        public let appVersionCode: Int?
        public let appVersionName: String?
        public let updatedAt: Int64?
        public let deviceId: String?
        public let deviceName: String?
        public let encryption: Encryption?

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(schemaVersion, forKey: .schemaVersion)
            try container.encode(appOrigin, forKey: .appOrigin)
            try container.encode(appVersionCode, forKey: .appVersionCode)
            try container.encode(appVersionName, forKey: .appVersionName)
            try container.encode(updatedAt, forKey: .updatedAt)
            try container.encode(deviceId, forKey: .deviceId)
            try container.encode(deviceName, forKey: .deviceName)
            try container.encode(encryption, forKey: .encryption)
        }
    }

    public struct Encryption: Codable {
        public let cipher: String
        public let kdf: ExchangeKDFParameters
        public let salt: String
        public let nonce: String
    }

    /// The user's data: what `data` holds in plain form and what `encryptedData` holds encrypted
    public struct Tree: Codable {
        public let services: [Service]
        public let groups: [Group]
        public let deleted: [Deleted]?

        private enum CodingKeys: String, CodingKey {
            case services, groups, deleted
        }

        public init(services: [Service], groups: [Group], deleted: [Deleted]?) {
            self.services = services
            self.groups = groups
            self.deleted = deleted
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            services = try container.decode([Service].self, forKey: .services)
            groups = try container.decodeIfPresent([Group].self, forKey: .groups) ?? []
            // Reading a file never deletes anything, so unreadable deletion records must not make it unreadable
            deleted = try? container.decodeIfPresent([Deleted].self, forKey: .deleted)
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(services, forKey: .services)
            try container.encode(groups, forKey: .groups)
            try container.encode(deleted, forKey: .deleted)
        }
    }

    public struct Service: Codable {
        public struct Otp: Codable {
            public let account: String?
            public let issuer: String?
            public let digits: Int?
            public let period: Int?
            public let algorithm: String?
            public let counter: Int?
            public let tokenType: String?
            public let source: String
            public let link: String?

            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(account, forKey: .account)
                try container.encode(issuer, forKey: .issuer)
                try container.encode(digits, forKey: .digits)
                try container.encode(period, forKey: .period)
                try container.encode(algorithm, forKey: .algorithm)
                try container.encode(counter, forKey: .counter)
                try container.encode(tokenType, forKey: .tokenType)
                try container.encode(source, forKey: .source)
                try container.encode(link, forKey: .link)
            }
        }

        public struct Order: Codable {
            public let position: Int
        }

        public struct Badge: Codable {
            public let color: String
        }

        public struct Icon: Codable {
            public struct Label: Codable {
                public let text: String
                public let backgroundColor: String
            }

            public struct IconCollection: Codable {
                public let id: String
            }

            public let selected: ExchangeData2.IconTypeString
            public let label: Label?
            public let iconCollection: IconCollection

            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(selected, forKey: .selected)
                try container.encode(label, forKey: .label)
                try container.encode(iconCollection, forKey: .iconCollection)
            }
        }

        public let name: String
        public let secret: String
        public let serviceTypeID: String?
        public let order: Order
        public let otp: Otp
        public let createdAt: Int64?
        public let updatedAt: Int64?
        public let badge: Badge?
        public let icon: Icon
        public let groupId: String?

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(name, forKey: .name)
            try container.encode(secret, forKey: .secret)
            try container.encode(serviceTypeID, forKey: .serviceTypeID)
            try container.encode(order, forKey: .order)
            try container.encode(otp, forKey: .otp)
            try container.encode(createdAt, forKey: .createdAt)
            try container.encode(updatedAt, forKey: .updatedAt)
            try container.encode(badge, forKey: .badge)
            try container.encode(icon, forKey: .icon)
            try container.encode(groupId, forKey: .groupId)
        }
    }

    public struct Group: Codable {
        public let id: String
        public let name: String
        public let isExpanded: Bool
        public let updatedAt: Int64?

        private enum CodingKeys: String, CodingKey {
            case id, name, isExpanded, updatedAt
        }

        public init(id: String, name: String, isExpanded: Bool, updatedAt: Int64?) {
            self.id = id
            self.name = name
            self.isExpanded = isExpanded
            self.updatedAt = updatedAt
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            isExpanded = try container.decodeIfPresent(Bool.self, forKey: .isExpanded) ?? true
            updatedAt = try container.decodeIfPresent(Int64.self, forKey: .updatedAt)
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encode(name, forKey: .name)
            try container.encode(isExpanded, forKey: .isExpanded)
            try container.encode(updatedAt, forKey: .updatedAt)
        }
    }

    /// A deletion record. A backup carries none and importing a file ignores them
    public struct Deleted: Codable {
        public let type: String
        public let id: String
        public let deletedAt: Int64
    }

    public let metadata: Metadata
    public let data: Tree?
    public let encryptedData: String?

    public var isEncrypted: Bool { encryptedData != nil }

    private enum CodingKeys: String, CodingKey {
        case metadata, data, encryptedData
    }

    init(metadata: Metadata, data: Tree?, encryptedData: String?) {
        self.metadata = metadata
        self.data = data
        self.encryptedData = encryptedData
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decode(SchemaVersionOnly.self, forKey: .metadata).schemaVersion
        guard version <= Self.schemaVersion else {
            // A newer file may look different: all that is said about it is that the app has to be updated
            metadata = Metadata(
                schemaVersion: version,
                appOrigin: nil,
                appVersionCode: nil,
                appVersionName: nil,
                updatedAt: nil,
                deviceId: nil,
                deviceName: nil,
                encryption: nil
            )
            data = nil
            encryptedData = nil
            return
        }
        metadata = try container.decode(Metadata.self, forKey: .metadata)
        data = try container.decodeIfPresent(Tree.self, forKey: .data)
        encryptedData = try container.decodeIfPresent(String.self, forKey: .encryptedData)

        let isPlain = data != nil && encryptedData == nil && metadata.encryption == nil
        let isEncrypted = data == nil && encryptedData != nil && metadata.encryption != nil
        guard version == Self.schemaVersion, isPlain || isEncrypted else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: container.codingPath,
                debugDescription: "Exactly one of data / encryptedData has to be set, encryption only with the latter"
            ))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(metadata, forKey: .metadata)
        try container.encode(data, forKey: .data)
        try container.encode(encryptedData, forKey: .encryptedData)
    }

    private struct SchemaVersionOnly: Decodable {
        let schemaVersion: Int
    }
}

// MARK: - Writing and reading the file

public enum ExchangeFileV5 {
    public enum DecryptResult {
        case success(ExchangeData5.Tree)
        case wrongPassword
        case cantReadFile
    }

    /// The file as it is saved: encrypted when there's a password, plain otherwise
    public static func encode(
        _ tree: ExchangeData5.Tree,
        password: String?,
        appVersionCode: Int,
        appVersionName: String,
        date: Date = Date()
    ) -> Data? {
        let encoder = makeEncoder()
        let encryption: ExchangeData5.Encryption?
        let encryptedData: String?

        if let password {
            let parameters = ExchangeKDFParameters.current
            let salt = ExchangeFileV5Cipher.randomBytes(count: ExchangeFileKeyDerivation.saltLength)
            let nonce = ExchangeFileV5Cipher.randomBytes(count: ExchangeFileV5Cipher.nonceLength)
            guard let plaintext = try? encoder.encode(tree),
                  let key = ExchangeFileKeyDerivation.deriveKey(for: password, parameters: parameters, salt: salt),
                  let sealed = ExchangeFileV5Cipher.seal(
                    plaintext,
                    key: key,
                    nonce: nonce,
                    schemaVersion: ExchangeData5.schemaVersion
                  )
            else { return nil }
            encryption = .init(
                cipher: ExchangeData5.cipherName,
                kdf: parameters,
                salt: salt.base64EncodedString(),
                nonce: nonce.base64EncodedString()
            )
            encryptedData = sealed.base64EncodedString()
        } else {
            encryption = nil
            encryptedData = nil
        }

        let file = ExchangeData5(
            metadata: .init(
                schemaVersion: ExchangeData5.schemaVersion,
                appOrigin: ExchangeData2.AppOrigin.ios.rawValue,
                appVersionCode: appVersionCode,
                appVersionName: appVersionName,
                updatedAt: date.exchangeTimestamp,
                deviceId: nil,
                deviceName: nil,
                encryption: encryption
            ),
            data: encryptedData == nil ? tree : nil,
            encryptedData: encryptedData
        )
        return try? encoder.encode(file)
    }

    public static func decrypt(_ file: ExchangeData5, password: String) -> DecryptResult {
        guard let encryption = file.metadata.encryption,
              let encryptedData = file.encryptedData,
              encryption.cipher == ExchangeData5.cipherName,
              encryption.kdf.isSupported,
              let salt = Data(base64Encoded: encryption.salt), !salt.isEmpty,
              let nonce = Data(base64Encoded: encryption.nonce),
              let sealed = Data(base64Encoded: encryptedData),
              let key = ExchangeFileKeyDerivation.deriveKey(for: password, parameters: encryption.kdf, salt: salt)
        else { return .cantReadFile }

        guard let plaintext = ExchangeFileV5Cipher.open(
            sealed,
            key: key,
            nonce: nonce,
            schemaVersion: file.metadata.schemaVersion
        ) else { return .wrongPassword }

        guard let tree = try? JSONDecoder().decode(ExchangeData5.Tree.self, from: plaintext) else {
            return .cantReadFile
        }
        return .success(tree)
    }

    private static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        return encoder
    }
}

// MARK: - Values

public extension Date {
    /// Milliseconds since 1970-01-01T00:00:00Z
    var exchangeTimestamp: Int64 {
        Int64((timeIntervalSince1970 * 1000).rounded())
    }

    init(exchangeTimestamp: Int64) {
        self.init(timeIntervalSince1970: TimeInterval(exchangeTimestamp) / 1000)
    }
}

extension ExchangeData5.Service {
    /// The same service as the older schemas describe it, so there's one way of turning a file into services
    var legacy: ExchangeData2.Service {
        .init(
            name: name,
            secret: secret,
            serviceTypeID: serviceTypeID,
            order: .init(position: order.position),
            otp: .init(
                account: otp.account,
                issuer: otp.issuer,
                digits: otp.digits,
                period: otp.period,
                algorithm: otp.algorithm,
                counter: otp.counter,
                tokenType: otp.tokenType,
                source: otp.source,
                link: otp.link
            ),
            createdAt: createdAt.map { Int($0) },
            updatedAt: updatedAt.map { Int($0) },
            badge: badge.map { .init(color: $0.color) },
            icon: .init(
                selected: icon.selected,
                label: icon.label.map { .init(text: $0.text, backgroundColor: $0.backgroundColor) },
                iconCollection: .init(id: icon.iconCollection.id)
            ),
            groupId: groupId
        )
    }
}
