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

enum MissingKeyKind {
    case encryptionError(CloudState.NotAvailableReason.EncryptionError)
    case localSystemKey
}

final class MissingKeyPresenter: ObservableObject {
    @Published var isWorking = false
    /// The step where the backup password is entered
    @Published var isEnteringPassword = false
    @Published var password = "" {
        didSet {
            if password != oldValue { isPasswordWrong = false }
        }
    }
    @Published private(set) var isVerifyingPassword = false
    @Published private(set) var isPasswordWrong = false

    /// A backup password always has a length within these limits (`BackupSetPasswordPresenter`) – the same rule
    /// as on the other screen that asks for it (`EncryptedByUserPasswordSyncPresenter`)
    var canCheckPassword: Bool {
        (Config.minSyncPasswordLength...Config.maxSyncPasswordLength).contains(password.count) && !isVerifyingPassword
    }

    private let flowController: MissingKeyFlowControlling
    private let interactor: MissingKeyModuleInteracting
    private let kind: MissingKeyKind
    /// A password was refused on this screen
    @Published private(set) var hasEnteredWrongPassword = false

    var title: String {
        switch kind {
        case .encryptionError(.missingSystemKey): T.Backup.missingKeyTitleSystem
        case .encryptionError(.missingUserKey): T.Backup.missingKeyTitleUser
        case .encryptionError(.missingAllKeys): T.Backup.missingKeyTitleAll
        case .encryptionError(.cantCreateEncryptionElements): T.Backup.errorCantCreateKeys
        case .encryptionError(.unreadableRecords): T.Backup.errorUnreadableRecords
        case .localSystemKey: T.Backup.missingKeyTitleLocalSystem
        }
    }

    var message: String? {
        switch kind {
        case .encryptionError: nil
        case .localSystemKey: T.Backup.missingKeyLocalSystemMsg
        }
    }

    var canEnterPassword: Bool {
        switch kind {
        case .encryptionError(.missingUserKey), .encryptionError(.missingAllKeys): true
        case .encryptionError, .localSystemKey: false
        }
    }

    var canClearBackup: Bool {
        switch kind {
        // With every key missing the password comes first: when it's right, only the system key is left to
        // bring back. Clearing is offered once a password was refused – the user may not know it any more.
        case .encryptionError(.missingAllKeys): hasEnteredWrongPassword
        case .localSystemKey: false
        case .encryptionError: true
        }
    }

    var canCreateSystemKey: Bool {
        switch kind {
        case .localSystemKey: true
        case .encryptionError: false
        }
    }

    init(
        flowController: MissingKeyFlowControlling,
        interactor: MissingKeyModuleInteracting,
        kind: MissingKeyKind
    ) {
        self.flowController = flowController
        self.interactor = interactor
        self.kind = kind
    }
}

extension MissingKeyPresenter {
    func onImport() {
        flowController.toImportKeys()
    }

    func onEnterPassword() {
        password = ""
        isPasswordWrong = false
        isEnteringPassword = true
    }

    func onCheckPassword() {
        guard canCheckPassword else { return }
        isVerifyingPassword = true
        // The key is derived off the main thread – the progress stays live
        interactor.recoverWithPassword(password) { [weak self] recovered in
            guard let self else { return }
            isVerifyingPassword = false
            if recovered {
                password = ""
                flowController.resolve()
            } else {
                isPasswordWrong = true
                hasEnteredWrongPassword = true
            }
        }
    }

    func onCreateSystemKey() {
        flowController.toCreateSystemKeyConfirmation { [weak self] in
            guard let self else { return }
            interactor.promoteLocalSystemKey()
            flowController.resolve()
        }
    }

    func onClearBackup() {
        flowController.toClearBackupConfirmation { [weak self] in
            self?.confirmClearBackup()
        }
    }

    func close() {
        // Not in the middle of erasing the backup or checking the password – the result has to be shown
        guard !isWorking, !isVerifyingPassword else { return }
        flowController.close()
    }
}

private extension MissingKeyPresenter {
    func confirmClearBackup() {
        isWorking = true
        interactor.eraseBackupAndCreateNewKeys { [weak self] erased in
            guard let self else { return }
            isWorking = false
            if erased {
                flowController.resolve()
            } else {
                flowController.toClearBackupFailed()
            }
        }
    }
}
