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

@Observable
final class ExporterPINPresenter {
    private let flowController: ExporterPINFlowControlling
    private let interactor: ExporterPINModuleInteracting
    private let password: String?

    var info: String = ""
    var isError: Bool = false
    var isLocked: Bool = false
    var shake: Bool = false
    var totalDigits: Int = 0
    var enteredDigitCount: Int = 0

    private var pin: [Int] = [] {
        didSet {
            enteredDigitCount = pin.count
        }
    }

    private var isExporting = false
    private let textChangeTime: Int = 3
    private let timer = CancellableTimer()

    init(flowController: ExporterPINFlowControlling, interactor: ExporterPINModuleInteracting, password: String?) {
        self.flowController = flowController
        self.interactor = interactor
        self.password = password
        self.totalDigits = interactor.currentCodeLength

        interactor.unlock = { [weak self] in self?.handleUnlock() }
        interactor.updateState = { [weak self] in self?.handleUpdateState() }
    }

    func viewWillAppear() {
        pin = []
        showPrompt()
    }

    /// The lock-out message while the input is locked, the prompt otherwise.
    private func showPrompt() {
        if interactor.isLocked {
            handleUpdateState()
        } else {
            configureNormalScreen()
        }
    }

    func onKeyPressed(_ key: TFPinKey) {
        guard !isLocked else { return }
        if let number = key.number, pin.count < totalDigits {
            pin.append(number)
            if pin.count >= totalDigits {
                DispatchQueue.main.asyncAfter(deadline: .now() + PINDotsAnimation.fillDuration) { [weak self] in
                    guard let self, self.pin.count >= self.totalDigits else { return }
                    self.pinGathered()
                }
            }
        } else if key.isDelete {
            _ = pin.popLast()
        }
    }

    func handleCancel() {
        flowController.toClose()
    }
}

extension ExporterPINPresenter: PINEntryPresenting {
    var isInputDisabled: Bool { isLocked }
}

private extension ExporterPINPresenter {
    func pinGathered() {
        guard !isExporting else { return }
        if interactor.verifyCode(pin) {
            isExporting = true
            interactor.export(with: password) { [weak self] url in
                self?.isExporting = false
                if let url {
                    self?.flowController.toExport(with: url)
                } else {
                    self?.flowController.toExportError()
                }
            }
        } else if interactor.registerFailedAttempt() {
            handleUpdateState()
        } else {
            invalidInput()
        }
    }

    func invalidInput() {
        pin = []
        shake.toggle()
        configureErrorScreen()
    }

    func configureNormalScreen() {
        isError = false
        info = T.Security.enterCurrentPin
    }

    func configureErrorScreen() {
        isError = true
        info = T.Security.incorrectPIN
        timer.start(interval: .seconds(textChangeTime)) { [weak self] in
            self?.configureNormalScreen()
            self?.timer.cancel()
        }
    }

    func handleUnlock() {
        isLocked = false
        pin = []
        configureNormalScreen()
    }

    func handleUpdateState() {
        timer.cancel()
        isLocked = true
        pin = []
        info = lockTimeMessage(secondsTillUnlock: interactor.secondsTillUnlock)
        isError = true
    }
}
