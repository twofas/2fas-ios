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
import Protection

enum BiometryAuthenticationResult {
    case autenticated
    case notAvailable
    case failed
}

public typealias PIN = Protection.PIN

final class Security: SecurityProtocol {
    private let codeStorage: CodeStorage
    private let biometric: BiometricAuth

    private let bioLimit: Int = 3
    
    private var isUserLoggedIn = false
    private var bioAuthCount: Int = 0
    private var timer: Timer?
    private var appInBackground = false

    private var completion: ((BiometryAuthenticationResult) -> Void)?
    private(set) var isAuthenticatingUsingBiometric = false
    
    init(biometric: BiometricAuth, codeStorage: CodeStorage) {
        self.biometric = biometric
        self.codeStorage = codeStorage
                
        biometric.delegate = self
    }
    
    var interactor: AppLockStateInteracting?
    var isAuthenticationRequired: Bool { isPINAuthEnabled && !isUserLoggedIn }
    
    func authSuccessfully() {
        isUserLoggedIn = true
        clearAuth()
        clearBio()
    }
    
    func authFailed() {
        guard interactor?.registerFailedPINAttempt() == true else { return }
        lockBio()
    }
    
    var canAuthorize: Bool { interactor?.isAppLocked == false }
    
    var currentCodeType: Protection.CodeType { codeStorage.currentType }
    
    func verifyPIN(_ PIN: Protection.PIN) -> Bool {
        let verify = codeStorage.validate(withPIN: PIN)
        return verify
    }
    
    func savePIN(PINValue: String, codeType: Protection.CodeType) {
        codeStorage.save(PINValue: PINValue, codeType: codeType)
    }
    
    var isPINAuthEnabled: Bool {
        codeStorage.isSet
    }
    
    func disablePINAuth() {
        codeStorage.remove()
    }
    
    func enableBioAuth() {
        assert(biometric.isAvailable)
        biometric.enable()
    }
    func disableBioAuth() {
        biometric.disable()
    }
    
    var isBioAuthAvailable: Bool {
        biometric.isAvailable
    }
    
    var isBioAuthEnabled: Bool {
        biometric.isEnabled
    }
    
    func authenticateUsingBiometry(
        reason: String,
        userInitiated: Bool,
        completion: @escaping (BiometryAuthenticationResult) -> Void
    ) {
        guard
            !appInBackground &&
            isBioAuthEnabled &&
            isBioAuthAvailable &&
            !isAuthenticatingUsingBiometric
        else {
            completion(.notAvailable)
            return
        }

        // Only automatic prompts count against the limit; a user-initiated request neither
        // consumes it nor clears the lock a cancelled prompt left behind.
        if !userInitiated {
            bioAuthCount += 1
            if bioAuthCount >= bioLimit {
                completion(.notAvailable)
                return
            }
        }
        isAuthenticatingUsingBiometric = true
        self.completion = completion

        interactor?.biometryAuthenticationStarted()
        biometric.authenticate(reason: reason)
    }
    
    func applicationWillEnterForeground() {
        appInBackground = false
        
        // Only the automatic biometry prompts start anew. The failed PIN attempts are cleared by a successful
        // authentication or used up by a lockout – never by a trip to the background.
        if interactor?.isAppLocked == false {
            clearBio()
        }
    }
    
    func applicationDidEnterBackground() {
        appInBackground = true
        clearTimer()
    }
    
    func applicationDidBecomeActive() {
        if interactor?.isAppLocked == true {
            startTimer()
        }
    }
    
    //
    func lockApplication() {
        isUserLoggedIn = false
    }
    
    // MARK: - Private
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true, block: { [weak self] timer in
            guard let self else {
                timer.invalidate()
                return
            }
            
            if self.interactor?.isAppLocked == false {
                timer.invalidate()
                self.timer = nil
                self.clearBio()
            }
        })
    }
    
    private func clearTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func timerFinished() {
        clearTimer()
    }
    
    private func clearBio() {
        bioAuthCount = 0
    }
    
    private func clearAuth() {
        interactor?.clearFailedPINAttempts()
    }
    
    private func lockBio() {
        bioAuthCount = bioLimit
    }
}

extension Security: BiometricAuthDelegate {
    func bioAuthSuccess() {
        isAuthenticatingUsingBiometric = false
        interactor?.biometryAuthenticationEnded()
        completion?(.autenticated)
        completion = nil
        clearBio()
        clearAuth()
    }

    func bioAuthFailed() {
        isAuthenticatingUsingBiometric = false
        interactor?.biometryAuthenticationEnded()
        completion?(.failed)
        completion = nil
    }

    func bioAuthUserCancelled() {
        isAuthenticatingUsingBiometric = false
        interactor?.biometryAuthenticationEnded()
        completion?(.notAvailable)
        completion = nil
        lockBio()
    }
}
