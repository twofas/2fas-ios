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

import UIKit
import SwiftUI
import Common

protocol BrowserExtensionPairingAlreadyPairedFlowControllerParent: AnyObject {
    func browserExtensionAlreadyPairedClose()
}

protocol BrowserExtensionPairingAlreadyPairedFlowControlling: AnyObject {
    func toClose()
}

final class BrowserExtensionPairingAlreadyPairedFlowController: FlowController {
    private weak var parent: BrowserExtensionPairingAlreadyPairedFlowControllerParent?

    static func push(
        in navigationController: UINavigationController,
        parent: BrowserExtensionPairingAlreadyPairedFlowControllerParent
    ) {
        let hosting = NavigationBarHiddenHostingController(rootView: AnyView(EmptyView()))
        hosting.ignoreKeyboardSafeArea()
        let flowController = BrowserExtensionPairingAlreadyPairedFlowController(viewController: hosting)
        flowController.parent = parent

        let presenter = BrowserExtensionPairingAlreadyPairedPresenter(
            flowController: flowController
        )
        hosting.rootView = AnyView(
            BrowserExtensionPairingAlreadyPairedView(action: presenter.handleCancel)
        )

        navigationController.pushViewController(hosting, animated: true)
    }
}

extension BrowserExtensionPairingAlreadyPairedFlowController: BrowserExtensionPairingAlreadyPairedFlowControlling {
    func toClose() {
        parent?.browserExtensionAlreadyPairedClose()
    }
}
