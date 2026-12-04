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

public extension Notification.Name {
    static let switchToSetupPIN = Notification.Name("switchToSetupPIN")
    static let switchToTokens = Notification.Name("switchToTokens")
    static let switchToBrowserExtension = Notification.Name("switchToBrowserExtension")
    static let orientationSizeWillChange = Notification.Name("orientationSizeWillChange")
    static let tokensScreenIsVisible = Notification.Name("tokensScreenIsVisible")
    static let activeSearchShouldFocus = Notification.Name("activeSearchShouldFocus")
    static let fileAwaitsOpening = Notification.Name("fileAwaitsOpening")
    static let lockScreenIsInactive = Notification.Name("lockScreenIsInactive")
    static let lockScreenIsActive = Notification.Name("lockScreenIsActive")
    static let userLoggedIn = Notification.Name("userLoggedIn")
    static let appStateDidChange = Notification.Name("appStateDidChange")
    static let quickActionRequested = Notification.Name("quickActionRequested")
    static let quickActionTokensRequested = Notification.Name("quickActionTokensRequested")
    /// The error the backup stopped on was saved, replaced or cleared
    static let syncErrorDidChange = Notification.Name("syncErrorDidChange")
    /// The user wants to do something about the keys the backup stopped on – the screen that says what can be
    /// done is asked for
    static let syncKeyProblemResolutionRequested = Notification.Name("syncKeyProblemResolutionRequested")
}
