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
import Common
import Data

protocol ExporterPINModuleInteracting: AnyObject {
    var unlock: Callback? { get set }
    var updateState: Callback? { get set }
    
    var isLocked: Bool { get }
    var currentCodeLength: Int { get }
    var secondsTillUnlock: Int { get }
    
    func verifyCode(_ code: [Int]) -> Bool
    /// Counts a wrong PIN together with the ones entered elsewhere, see
    /// `AppLockStateInteracting.registerFailedPINAttempt`. `true` when it locked the app.
    func registerFailedAttempt() -> Bool
    func export(with password: String?, completion: @escaping (URL?) -> Void)
}

final class ExporterPINModuleInteractor {
    private let protectionInteractor: ProtectionInteracting
    private let exportToFileInteractor: ExportToFileInteracting
    private let timerInteractor: TimerInteracting
    private let appLockStateInteractor: AppLockStateInteracting
    
    var unlock: Callback?
    var updateState: Callback?
    
    init(
        protectionInteractor: ProtectionInteracting,
        exportToFileInteractor: ExportToFileInteracting,
        timerInteractor: TimerInteracting,
        appLockStateInteractor: AppLockStateInteracting
    ) {
        self.protectionInteractor = protectionInteractor
        self.exportToFileInteractor = exportToFileInteractor
        self.timerInteractor = timerInteractor
        self.appLockStateInteractor = appLockStateInteractor
        
        timerInteractor.timerTicked = { [weak self] in
            guard let self else { return }
            if !self.isLocked {
                timerInteractor.pause()
                self.unlock?()
            } else {
                self.updateState?()
            }
        }
        // Opened during a lockout – keep the screen up to date until it ends
        if isLocked {
            timerInteractor.start()
        }
    }
    
    deinit {
        timerInteractor.destroy()
    }
}

extension ExporterPINModuleInteractor: ExporterPINModuleInteracting {
    var currentCodeLength: Int {
        protectionInteractor.currentCodeLength
    }
    
    var secondsTillUnlock: Int {
        appLockStateInteractor.appLockRemainingSeconds ?? 0
    }
    
    var isLocked: Bool {
        appLockStateInteractor.isAppLocked
    }
    
    func verifyCode(_ code: [Int]) -> Bool {
        let isCorrect = protectionInteractor.isPINCorrect(code)
        if isCorrect {
            appLockStateInteractor.clearFailedPINAttempts()
        }
        return isCorrect
    }
    
    func registerFailedAttempt() -> Bool {
        guard appLockStateInteractor.registerFailedPINAttempt() else { return false }
        timerInteractor.start()
        return true
    }
    
    func export(with password: String?, completion: @escaping (URL?) -> Void) {
        exportToFileInteractor.export(with: password, completion: completion)
    }
}
