//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2025 Two Factor Authentication Service, Inc.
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
import Common
import Data

final class EncryptedByUserPasswordSyncPresenter: ObservableObject {
    @Published var isWorking = false
    @Published var wrongPassword = false
    @Published var isDone = false
    @Published var migrationFailureReason: CloudState.NotAvailableReason?
    @Published var password: String = "" {
        didSet {
            checkPasswordEnabled = password.count >= Config.minSyncPasswordLength &&
            password.count <= Config.maxSyncPasswordLength
        }
    }
    @Published var checkPasswordEnabled = false
    
    lazy var callback: (MigrationResult) -> Void = { [weak self] result in
        switch result {
        case .success: self?.toSuccess()
        case .error(let reason): self?.toFailure(reason)
        }
    }
    private let flowController: EncryptedByUserPasswordSyncFlowControlling
    private let interactor: EncryptedByUserPasswordSyncModuleInteracting
    private let flowType: EncryptedByUserPasswordSyncType
    
    var isVerifyingPassword: Bool {
        switch flowType {
        case .enterPassword: false
        case .verifyPassword: true
        }
    }
    
    var isRemovingPassword: Bool {
        switch flowType {
        case .enterPassword: false
        case .verifyPassword(let reason):
            switch reason {
            case .changePassword: false
            case .removePassword: true
            }
        }
    }

    var title: String {
        if isRemovingPassword {
            T.backupSettingsPasswordRemoveTitle
        } else if isVerifyingPassword {
            T.Backup.changePassword
        } else {
            T.Commons.icloudBackupPassword
        }
    }
    
    init(
        flowController: EncryptedByUserPasswordSyncFlowControlling,
        interactor: EncryptedByUserPasswordSyncModuleInteracting,
        flowType: EncryptedByUserPasswordSyncType
    ) {
        self.flowController = flowController
        self.interactor = interactor
        self.flowType = flowType
        
        interactor.syncSuccess = { [weak self] in self?.toSuccess() }
        interactor.syncFailure = { [weak self] in self?.toFailure($0) }
    }
}

extension EncryptedByUserPasswordSyncPresenter {
    func close() {
        flowController.close()
    }
    
    func onCheckPassword() {
        guard checkPasswordEnabled, !isWorking else { return }
        if isVerifyingPassword {
            isWorking = true
            interactor.verifyPassword(password) { [weak self] isCorrect in
                self?.passwordVerified(isCorrect)
            }
        } else {
            wrongPassword = false
            isWorking = true
            interactor.setApplayinChanges()
            interactor.setPassword(password)
        }
    }
}

private extension EncryptedByUserPasswordSyncPresenter {
    func passwordVerified(_ isCorrect: Bool) {
        isWorking = false
        guard isCorrect else {
            wrongPassword = true
            return
        }
        wrongPassword = false
        switch flowType {
        case .enterPassword: break
        case .verifyPassword(let next):
            switch next {
            case .changePassword:
                flowController.toChangePassword()
            case .removePassword:
                guard interactor.removePassword() else {
                    // Nothing was started, so no sync will say how it ended
                    toFailure(.encryptionError(encryptionError: .missingSystemKey))
                    return
                }
                isWorking = true
                interactor.setApplayinChanges()
            }
        }
    }
    
    func toSuccess() {
        migrationFailureReason = nil
        wrongPassword = false
        isWorking = false
        isDone = true
    }
    
    func toFailure(_ reason: CloudState.NotAvailableReason) {
        if reason == .cloudEncryptedUser {
            migrationFailureReason = nil
            wrongPassword = true
            isWorking = false
            return
        }
        
        migrationFailureReason = reason
        wrongPassword = false
        
        isWorking = false
    }
}
