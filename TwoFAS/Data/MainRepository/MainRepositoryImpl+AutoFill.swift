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
import Common
import Storage
import Protection

extension MainRepositoryImpl {
    /// The inbox through which the AutoFill extension hands over new associations
    var autoFillInbox: AutoFillInbox {
        AutoFillInbox(cipher: protectionModule.localStorageCipher)
    }

    var isLocalDataUnavailable: Bool {
        storage.isLocalDataUnavailable
    }

    var isAutoFillPINBypassEnabled: Bool {
        protectionModule.extensionsStorage.isAutoFillPINBypassEnabled
    }

    func saveAutoFillPINBypassEnabled(_ value: Bool) {
        protectionModule.extensionsStorage.saveAutoFillPINBypassEnabled(value)
    }

    var isAutoFillBlocked: Bool {
        protectionModule.extensionsStorage.isAutoFillBlocked
    }

    func saveAutoFillBlocked(_ value: Bool) {
        protectionModule.extensionsStorage.saveAutoFillBlocked(value)
    }

    func autoFillService(for secret: String) -> AutoFillService? {
        storage.autoFillService.service(for: secret)
    }

    func createAutoFillAssociation(_ association: AutoFillAssociation) {
        storageRepository.createAutoFillAssociation(association)
    }

    func listAllAutoFillAssociations() -> [AutoFillAssociation] {
        storageRepository.listAllAutoFillAssociations()
    }

    func listAutoFillAssociations(for secret: String) -> [AutoFillAssociation] {
        storageRepository.listAutoFillAssociations(for: secret)
    }

    func removeAutoFillAssociation(id: UUID) {
        storageRepository.removeAutoFillAssociation(id: id)
    }

    func removeAutoFillAssociations(for secret: String) {
        storageRepository.removeAutoFillAssociations(for: secret)
    }

    func removeOrphanedAutoFillAssociations() -> Int {
        storageRepository.removeOrphanedAutoFillAssociations()
    }
}
