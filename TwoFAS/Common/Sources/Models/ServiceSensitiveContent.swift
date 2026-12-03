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

import Foundation
import CryptoKit

public struct ServiceSensitiveContent: Codable, Equatable {
    public var secret: String
    public var name: String
    public var additionalInfo: String?
    public var rawIssuer: String?
    public var otpAuth: String?
    public var labelTitle: String
    public var serviceTypeID: ServiceTypeID?
    public var iconTypeID: IconTypeID

    public init(
        secret: String,
        name: String,
        additionalInfo: String?,
        rawIssuer: String?,
        otpAuth: String?,
        labelTitle: String,
        serviceTypeID: ServiceTypeID?,
        iconTypeID: IconTypeID
    ) {
        self.secret = secret
        self.name = name
        self.additionalInfo = additionalInfo
        self.rawIssuer = rawIssuer
        self.otpAuth = otpAuth
        self.labelTitle = labelTitle
        self.serviceTypeID = serviceTypeID
        self.iconTypeID = iconTypeID
    }
}

/// The sealed content of a section (category)
public struct SectionSensitiveContent: Codable, Equatable {
    public var title: String

    public init(title: String) {
        self.title = title
    }
}

/// The sealed content of the record of a deleted service. The secret is kept only until the deletion gets its
/// sync identifier. The portable identifier stays for as long as the record does – it's what names the deleted
/// service on any device and platform, and it doesn't give the secret away.
public struct DeletedServiceSensitiveContent: Codable, Equatable {
    public var secret: String?
    /// `ServicePortableID.make(secret:)`. Missing in the records written before it was introduced – it's
    /// derived from the secret then.
    public var portableID: Data?

    public init(secret: String?, portableID: Data? = nil) {
        self.secret = secret
        self.portableID = portableID
    }

    /// The content of a new record: the secret with its portable identifier
    public init(secret: String) {
        self.init(secret: secret, portableID: ServicePortableID.make(secret: secret))
    }

    /// The portable identifier, also for a record that has the secret only
    public var resolvedPortableID: Data? {
        portableID ?? secret.map(ServicePortableID.make)
    }

    /// What is left once the secret isn't needed. `nil` when nothing identifies the service.
    public var withoutSecret: DeletedServiceSensitiveContent? {
        guard let resolvedPortableID else { return nil }
        return DeletedServiceSensitiveContent(secret: nil, portableID: resolvedPortableID)
    }
}

/// The identifier of a service that every 2FAS client derives the same way from the secret alone – no key of
/// a device, an account or a file takes part. It names a deleted service (a tombstone) wherever the deletion
/// has to be recognized by another device or platform. One-way: it tells whether a known secret was deleted,
/// never what the secret is.
///
/// `SHA-256( UTF-8("2fas.service.v1") ‖ 0x00 ‖ UTF-8(secret) )` – 32 bytes. The secret is normalized first:
/// whitespace, `=`, `-` and `\` are removed and the rest is uppercased. No other character is dropped – two
/// secrets the app tells apart never get the same identifier.
public enum ServicePortableID {
    public static let byteCount = 32
    private static let domain = "2fas.service.v1"

    public static func make(secret: String) -> Data {
        var message = Data(domain.utf8)
        message.append(0)
        message.append(Data(normalized(secret).utf8))
        return Data(SHA256.hash(data: message))
    }

    /// How every client writes the secret down before hashing it
    public static func normalized(_ secret: String) -> String {
        String(secret.unicodeScalars.filter { scalar in
            !CharacterSet.whitespacesAndNewlines.contains(scalar) && !"=-\\".unicodeScalars.contains(scalar)
        }).uppercased()
    }

    /// Lowercase hex – how the identifier is written in a file
    public static func string(_ identifier: Data) -> String {
        identifier.map { String(format: "%02x", $0) }.joined()
    }
}

/// The sealed content of a paired browser extension
public struct PairingSensitiveContent: Codable, Equatable {
    public var extensionID: String
    public var name: String
    public var publicKey: String

    public init(extensionID: String, name: String, publicKey: String) {
        self.extensionID = extensionID
        self.name = name
        self.publicKey = publicKey
    }
}
