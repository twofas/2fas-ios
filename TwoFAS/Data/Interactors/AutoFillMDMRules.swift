//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2024 Two Factor Authentication Service, Inc.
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
import Common

/// The extension can't read the managed configuration, so the policy is mirrored into its storage
final class AutoFillMDMRules {
    private let storage: AutoFillStoring
    private let autoFillInteractor: AutoFillInteracting

    init(storage: AutoFillStoring, autoFillInteractor: AutoFillInteracting) {
        self.storage = storage
        self.autoFillInteractor = autoFillInteractor
    }

    func apply() {
        let isBlocked = storage.mdmIsAutoFillBlocked
        let changed = storage.isAutoFillBlocked != isBlocked
        storage.saveAutoFillBlocked(isBlocked)

        if storage.mdmIsPasscodeRequried {
            storage.saveAutoFillPINBypassEnabled(false)
        }

        if changed {
            Log("AutoFillMDMRules - AutoFill blocked: \(isBlocked), reconciling", module: .interactor)
            autoFillInteractor.reconcile()
        }
    }
}
