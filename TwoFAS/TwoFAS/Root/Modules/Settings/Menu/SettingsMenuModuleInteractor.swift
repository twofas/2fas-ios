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
import Data

protocol SettingsMenuModuleInteracting: AnyObject {
    var isSecurityEnabled: Bool { get }
    var areWidgetsEnabled: Bool { get }
    var shouldShowWidgetWarning: Bool { get }
    var hasSSLNetworkError: Bool { get }
    var hasActiveBrowserExtension: Bool { get }
    var isBrowserExtensionAllowed: Bool { get }
    var is2PASSInstalled: Bool { get }
    /// The backup was ended by an error the user didn't dismiss yet
    var hasSyncError: Bool { get }
    
    func enableWidgets()
    func disableWidgets()
}

final class SettingsMenuModuleInteractor {
    private let widgetsInteractor: WidgetsInteracting
    private let protectionInteractor: ProtectionInteracting
    private let networkStatusInteractor: NetworkStatusInteracting
    private let pairingDeviceInteractor: PairingWebExtensionInteracting
    private let mdmInteractor: MDMInteracting
    private let appInfoInteractor: AppInfoInteracting
    private let syncErrorInteractor: SyncErrorInteracting
    
    init(
        widgetsInteractor: WidgetsInteracting,
        protectionInteractor: ProtectionInteracting,
        networkStatusInteractor: NetworkStatusInteracting,
        pairingDeviceInteractor: PairingWebExtensionInteracting,
        mdmInteractor: MDMInteracting,
        appInfoInteractor: AppInfoInteracting,
        syncErrorInteractor: SyncErrorInteracting
    ) {
        self.widgetsInteractor = widgetsInteractor
        self.protectionInteractor = protectionInteractor
        self.networkStatusInteractor = networkStatusInteractor
        self.pairingDeviceInteractor = pairingDeviceInteractor
        self.mdmInteractor = mdmInteractor
        self.appInfoInteractor = appInfoInteractor
        self.syncErrorInteractor = syncErrorInteractor
    }
}

extension SettingsMenuModuleInteractor: SettingsMenuModuleInteracting {
    var isSecurityEnabled: Bool { protectionInteractor.isPINSet }
    var areWidgetsEnabled: Bool { widgetsInteractor.areEnabled }
    var shouldShowWidgetWarning: Bool { widgetsInteractor.showWarning }
    var hasSSLNetworkError: Bool { networkStatusInteractor.hasSSLNetworkError }
    var hasActiveBrowserExtension: Bool { pairingDeviceInteractor.hasActiveBrowserExtension }
    var isBrowserExtensionAllowed: Bool { !mdmInteractor.isBrowserExtensionBlocked }
        
    func enableWidgets() {
        widgetsInteractor.enable()
    }
    
    func disableWidgets() {
        widgetsInteractor.disable()
    }
    
    var is2PASSInstalled: Bool {
        appInfoInteractor.is2FASPASSInstalled
    }
    
    var hasSyncError: Bool {
        syncErrorInteractor.syncError != nil
    }
}
