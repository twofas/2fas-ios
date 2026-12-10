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

import SwiftUI

/// Save/confirm action for navigation bars: the system "done" button.
///
/// On iOS 26 and later this is the system confirm button (the prominent checkmark), which the
/// system dims while the action is unavailable. `title` names the action for VoiceOver and is
/// the button's label on earlier systems, where there is no system confirm button.
///
/// ```swift
/// ToolbarItem(placement: .topBarTrailing) {
///     TFSaveButton(T.Commons.pair, isEnabled: presenter.isAddServiceEnabled) {
///         presenter.handlePair()
///     }
/// }
/// ```
public struct TFSaveButton: View {
    private let title: String
    private let isEnabled: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        if #available(iOS 26.0, *) {
            Button(role: .confirm, action: action)
                .tint(.accentsBrand)
                .accessibilityLabel(title)
                .disabled(!isEnabled)
        } else {
            Button(title, action: action)
                .fontWeight(.semibold)
                .tint(.accentsBrand)
                .disabled(!isEnabled)
        }
    }
}
