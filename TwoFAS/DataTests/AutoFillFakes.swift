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
@testable import Data

/// Behaves like the storage: secrets come back uppercased, a stored (secret, host) pair isn't added again.
final class AutoFillStoringFake: AutoFillStoring {
    var services: [AutoFillService] = []
    var associations: [AutoFillAssociation] = []
    var isLocalDataUnavailable = false
    var isPINSet = false
    var isAutoFillPINBypassEnabled = false
    var isAutoFillBlocked = false
    var mdmIsAutoFillBlocked = false
    var mdmIsPasscodeRequried = false
    var onCreate: ((AutoFillAssociation) -> Void)?
    private(set) var removeOrphansCount = 0

    func autoFillService(for secret: String) -> AutoFillService? {
        services.first { $0.secret.uppercased() == secret.uppercased() }
    }

    func createAutoFillAssociation(_ association: AutoFillAssociation) {
        onCreate?(association)
        let secret = association.secret.uppercased()
        guard !associations.contains(where: { $0.secret == secret && $0.host == association.host }) else { return }
        associations.append(
            AutoFillAssociation(
                id: association.id,
                secret: secret,
                host: association.host,
                createdAt: association.createdAt
            )
        )
    }

    func listAllAutoFillAssociations() -> [AutoFillAssociation] {
        associations
    }

    func listAutoFillAssociations(for secret: String) -> [AutoFillAssociation] {
        associations.filter { $0.secret == secret.uppercased() }.sorted { $0.host < $1.host }
    }

    func removeAutoFillAssociation(id: UUID) {
        associations.removeAll { $0.id == id }
    }

    func removeAutoFillAssociations(for secret: String) {
        associations.removeAll { $0.secret == secret.uppercased() }
    }

    /// Like the storage: an association is kept while a not trashed TOTP or Steam service has its secret
    func removeOrphanedAutoFillAssociations() -> Int {
        removeOrphansCount += 1
        let live = Set(services.filter { $0.tokenType != .hotp }.map { $0.secret.uppercased() })
        let count = associations.count
        associations.removeAll { !live.contains($0.secret) }
        return count - associations.count
    }

    func saveAutoFillPINBypassEnabled(_ value: Bool) {
        isAutoFillPINBypassEnabled = value
    }

    func saveAutoFillBlocked(_ value: Bool) {
        isAutoFillBlocked = value
    }
}

final class AutoFillInteractingFake: AutoFillInteracting {
    private(set) var removedForSecrets: [Secret] = []
    private(set) var reconcileCount = 0

    func isEnabledInSystem() async -> Bool { false }
    func requestToEnable() async -> Bool { false }
    func openSystemSettings() {}
    var isBlocked: Bool { false }
    var canBypassPIN: Bool { false }
    var isPINBypassEnabled: Bool { false }
    func setPINBypassEnabled(_ enabled: Bool) {}
    func associations(for secret: Secret) -> [AutoFillAssociation] { [] }
    func addAssociation(rawHost: String, secret: Secret) -> AutoFillAddResult { .invalidHost }
    func removeAssociation(_ association: AutoFillAssociation) {}
    func removeAssociations(for secret: Secret) { removedForSecrets.append(secret) }
    func mergeInboxAndReconcile() {}
    func reconcile() { reconcileCount += 1 }
}
