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

extension SettingsMenuPresenter {
    func buildMenu() -> [SettingsMenuSection] {
        let networkSSLError = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.exclamationmarkTriangleFill),
                    title: T.Settings.sslErrorDescription,
                    accessory: .warning,
                    isEnabled: false
                )
            ])

        let backup = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.cloudFill),
                    title: T.Backup._2fasBackup,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .backup),
                    showsBadge: interactor.hasSyncError
                )
            ]
        )

        let securityDescription: String = {
            if interactor.isSecurityEnabled {
                return T.Commons.on
            }
            return T.Commons.off
        }()
        let security = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.staroflifeShield),
                    title: T.Settings.appSecurity,
                    info: securityDescription,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .security)
                )
            ]
        )
        let browerExtensionDescription: String = {
            if interactor.hasActiveBrowserExtension {
                return T.Commons.on
            }
            return T.Commons.off
        }()
        let browerExtension = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.puzzlepieceExtensionFill),
                    title: T.Browser.browserExtensionSettings,
                    info: browerExtensionDescription,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .browserExtension)
                ),
                .init(
                    icon: .symbol(.lockAppleWatch),
                    title: T.Settings.appleWatch,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .appleWatch)
                )
            ]
        )

        let areWidgetsOn = interactor.areWidgetsEnabled
        let preferences = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.eyeFill),
                    title: T.Settings.appearance,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .appearance)
                ),
                .init(
                    icon: .symbol(.squareGrid2x2Fill),
                    title: T.Settings.widgets,
                    accessory: .toggle(kind: .widgets, isOn: areWidgetsOn)
                ),
                .init(
                    icon: .symbol(.keyHorizontalFill),
                    title: T.Autofill.title,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .autoFill)
                )
            ],
            footer: T.Settings.displaySelectedServices
        )

        let manageTokens = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.arrowLeftArrowRight),
                    title: T.Settings.transfer,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .transfer)
                ),
                .init(
                    icon: .symbol(.trashFill),
                    title: T.Settings.trashOption,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .trash)
                )
            ]
        )

        let pass = SettingsMenuSection(
            cells: [
                .init(
                    icon: .brand(Asset.settingsPass.image),
                    title: interactor.is2PASSInstalled ? T.settingsOpenTwofass : T.settingsOpenTwofassAppstore,
                    accessory: .external,
                    action: .navigation(navigatesTo: interactor.is2PASSInstalled ? .openPass : .appStorePass),
                    rememberPosition: false
                )
            ],
            footer: nil
        )

        let info = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.questionmarkCircleFill),
                    title: T.Settings.support,
                    accessory: .external,
                    action: .navigation(navigatesTo: .faq),
                    rememberPosition: false
                ),
                .init(
                    icon: .symbol(.infoCircleFill),
                    title: T.Settings.about,
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .about)
                )
            ],
            footer: T.Settings.infoFooter
        )

        var menu: [SettingsMenuSection] = []
        if interactor.hasSSLNetworkError && interactor.hasActiveBrowserExtension {
            menu.append(networkSSLError)
        }

        menu.append(contentsOf: [
            backup,
            security
        ])

        if interactor.isBrowserExtensionAllowed {
            menu.append(browerExtension)
        }

        menu.append(contentsOf: [
            preferences,
            manageTokens,
            pass,
            info
        ])

        #if DEV
        let debug = SettingsMenuSection(
            cells: [
                .init(
                    icon: .symbol(.ladybugFill),
                    title: "Debug",
                    accessory: .arrow,
                    action: .navigation(navigatesTo: .debug)
                )
            ]
        )
        menu.append(debug)
        #endif

        return menu
    }
}
