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
import Common

protocol RootViewControlling: AnyObject {
    func hideAllNotifications()
    func rateApp()
    func tokenCopied()
}

final class RootViewController: UIViewController {
    var presenter: RootPresenter!

    private let keyboardHold = KeyboardHold()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.backgroundsPrimary.uiColor
        Theme.applyAppearance()
    }
    
    override var shouldAutorotate: Bool { UIDevice.isiPad }

    /// `false` until a keyboard has been up in this run of the app: before that the keyboard
    /// that takes over from the input `holdKeyboard` puts up comes without its keys while the
    /// app is inactive, so there is nothing to gain. Also `false` while VoiceOver runs: the hold
    /// makes this window the key window while the lock screen still covers it.
    var canHoldKeyboard: Bool {
        keyboardHold.keyboardHasBeenUp && !UIAccessibility.isVoiceOverRunning
    }

    /// Puts up an input nobody sees, unless it is up already, and the keyboard counts as up; a
    /// text field in this window that becomes the first responder takes the keyboard over at
    /// once. Calls `ready` once the input is up, or once there is no point waiting any longer.
    func holdKeyboard(ready: Callback?) {
        if keyboardHold.superview == nil {
            view.addSubview(keyboardHold)
        }
        keyboardHold.hold(ready: ready)
    }

    /// Lets go of the input `holdKeyboard` put up, unless a text field has taken it over.
    func releaseKeyboard() {
        keyboardHold.release()
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        NotificationCenter.default.post(Notification(name: Notification.Name.orientationSizeWillChange))
    }
}

extension RootViewController: RootViewControlling {
    func hideAllNotifications() {
        ToastPresenter.shared.dismissAll(animated: false)
    }

    func rateApp() {
        RatingController.uiIsVisible()
    }

    func tokenCopied() {
        func flashNotification() {
            VoiceOver.say(T.Notifications.tokenCopied)
            ToastPresenter.shared.presentTokenCopied()
        }

        if UIApplication.keyWindow != nil && view != nil {
            flashNotification()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(1)) {
                flashNotification()
            }
        }
    }
}

/// A text field nobody sees, whose input is a point high and clear and which takes no text: it
/// only keeps the keyboard up.
private final class KeyboardHold: UITextField {
    /// How long `hold` waits for the input to come up, at most.
    private static let timeout: TimeInterval = 1

    /// Whether a keyboard other than this one has been up in this run of the app.
    private(set) var keyboardHasBeenUp = false

    private let input = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 1))
    private var waiting: [Callback] = []
    /// Checks every frame whether the input is up, while someone waits for it.
    private var watch: CADisplayLink?
    private var watchStart: CFTimeInterval = 0

    /// The input is in the keyboard's window, and the keyboard's scene is in the foreground. The
    /// input can get there while that scene is still in the background, when the app asks for it
    /// on its way to the foreground; it then stays out of sight until the app is active.
    private var isUp: Bool {
        guard let state = input.window?.windowScene?.activationState else { return false }
        return state == .foregroundActive || state == .foregroundInactive
    }

    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
        // An input with no height counts as no keyboard.
        input.backgroundColor = .clear
        input.isUserInteractionEnabled = false
        inputView = input
        // Not hidden, which would keep it from becoming the first responder.
        alpha = 0.01
        tintColor = .clear
        isAccessibilityElement = false
        accessibilityElementsHidden = true
        autocorrectionType = .no
        spellCheckingType = .no
        inputAssistantItem.leadingBarButtonGroups = []
        inputAssistantItem.trailingBarButtonGroups = []
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func hold(ready: Callback?) {
        if let ready {
            waiting.append(ready)
        }
        guard isFirstResponder || becomeFirstResponder(), !isUp else {
            finish()
            return
        }
        guard !waiting.isEmpty, watch == nil else { return }
        let watch = CADisplayLink(target: self, selector: #selector(checkIsUp))
        watch.add(to: .main, forMode: .common)
        self.watch = watch
        watchStart = CACurrentMediaTime()
    }

    func release() {
        stopWatching()
        waiting = []
        guard isFirstResponder else { return }
        resignFirstResponder()
    }

    override func insertText(_ text: String) {}
    override func deleteBackward() {}
}

private extension KeyboardHold {
    @objc
    func checkIsUp() {
        guard isUp || CACurrentMediaTime() - watchStart > Self.timeout else { return }
        finish()
    }

    func finish() {
        stopWatching()
        let waiting = waiting
        self.waiting = []
        waiting.forEach { $0() }
    }

    func stopWatching() {
        // The display link keeps its target until invalidated.
        watch?.invalidate()
        watch = nil
    }

    @objc
    func keyboardWillShow(_ notification: Notification) {
        guard !isFirstResponder else { return }
        keyboardHasBeenUp = true
    }
}
