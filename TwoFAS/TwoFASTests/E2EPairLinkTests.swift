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

#if DEBUG
import Foundation
import Testing
import Data

struct E2EPairLinkTests {
    private let extensionID = "2e7849e8-f58b-405a-988b-536567ac5c1b"

    @Test func encodedExtensionQRGivesExtensionID() throws {
        let url = try #require(URL(string: "twofasauth://e2e-pair?qr=twofas_c%3A%2F%2F\(extensionID)"))
        #expect(Code.isE2EPairLink(url))
        #expect(Code.e2ePairExtensionID(from: url) == extensionID)
    }

    @Test func otpAuthQRIsRejected() throws {
        let otpAuth = "otpauth%3A%2F%2Ftotp%2FService%3Fsecret%3DJBSWY3DPEHPK3PXP"
        let url = try #require(URL(string: "twofasauth://e2e-pair?qr=\(otpAuth)"))
        #expect(Code.isE2EPairLink(url))
        #expect(Code.e2ePairExtensionID(from: url) == nil)
    }

    @Test(arguments: [
        "twofasauth://e2e-pair",
        "twofasauth://e2e-pair?qr=",
        "twofasauth://e2e-pair?code=twofas_c%3A%2F%2F2e7849e8-f58b-405a-988b-536567ac5c1b",
        "twofasauth://e2e-pair?qr=twofas_c%3A%2F%2F"
    ])
    func missingOrEmptyQRIsRejected(link: String) throws {
        let url = try #require(URL(string: link))
        #expect(Code.e2ePairExtensionID(from: url) == nil)
    }

    @Test(arguments: [
        "twofas://e2e-pair?qr=twofas_c%3A%2F%2F2e7849e8-f58b-405a-988b-536567ac5c1b",
        "twofasauth://open?qr=twofas_c%3A%2F%2F2e7849e8-f58b-405a-988b-536567ac5c1b"
    ])
    func otherLinksAreNotE2EPairLinks(link: String) throws {
        let url = try #require(URL(string: link))
        #expect(!Code.isE2EPairLink(url))
        #expect(Code.e2ePairExtensionID(from: url) == nil)
    }
}
#endif
