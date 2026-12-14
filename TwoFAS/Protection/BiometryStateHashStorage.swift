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

import Foundation
import KeychainAccess
#if os(iOS)
import Common
#elseif os(watchOS)
import CommonWatch
#endif

enum BiometryStateHashStorage {
    private static let keychainTokens = Keychain(service: Config.keychain)
        .synchronizable(false)
        .accessibility(.afterFirstUnlockThisDeviceOnly)
    
    private static let appKey = "com.2fas.biometryStateHashStorage"
    private static let extensionKey = "com.2fas.biometryStateHashStorage.extension"
    /// An app extension gets its own state from the system, which never matches the app's one – each keeps its own.
    static let isExtension = Bundle.main.bundleURL.pathExtension == "appex"
    private static var key: String { isExtension ? extensionKey : appKey }
        
    static func save(stateHash: Data) {
        keychainTokens[data: key] = stateHash
    }
    
    /// Forgets the state of the app and of its extensions
    static func clear() {
        keychainTokens[data: appKey] = nil
        keychainTokens[data: extensionKey] = nil
    }
    
    /// Forgets the state kept by this process only
    static func clearCurrent() {
        keychainTokens[data: key] = nil
    }
    
    static var stateHash: Data? {
        keychainTokens[data: key]
    }
}
