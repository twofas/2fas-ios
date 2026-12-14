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

/// A line of the header's small text.
public struct PINSubtitle: View {
    let text: String
    let color: AppColor
    var style: TextStyle = .body

    public init(_ text: String, color: AppColor, style: TextStyle = .body) {
        self.text = text
        self.color = color
        self.style = style
    }

    public var body: some View {
        Text(text)
            .textStyle(style)
            .multilineTextAlignment(.center)
            .lineLimit(nil)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// An info message of the lock screen: the wrong-PIN note between the header and the dots,
/// or the lock-out notice in the keypad's place. Fades in and out, keeps off the screen edges,
/// and takes no layout space of its own, so nothing moves around it.
public struct PINInfoMessage: View {
    /// The message's appearance.
    public static let fadeIn: Animation = .easeInOut(duration: 0.2)
    /// The message's disappearance, quicker: it is on its way out because of something the
    /// user did.
    public static let fadeOut: Animation = .easeInOut(duration: 0.1)

    let info: String?
    var color: AppColor = .accentsBrand
    var style: TextStyle = .body
    /// Keeps the message out even when there is one, e.g. while the screen is on the splash.
    var isHidden = false
    /// Animation of the message's appearance; `fadeIn` unless the caller has a beat of its
    /// own, `nil` for an instant switch.
    var reveal: Animation? = PINInfoMessage.fadeIn

    public init(
        info: String?,
        color: AppColor = .accentsBrand,
        style: TextStyle = .body,
        isHidden: Bool = false,
        reveal: Animation? = PINInfoMessage.fadeIn
    ) {
        self.info = info
        self.color = color
        self.style = style
        self.isHidden = isHidden
        self.reveal = reveal
    }

    private var isShown: Bool {
        info != nil && !isHidden
    }

    public var body: some View {
        // A removed view keeps its wording for the length of its transition, so the message
        // fades out reading as it did; a wording change while shown stays in place.
        ZStack {
            if let info, isShown {
                PINSubtitle(info, color: color, style: style)
                    .transition(.opacity)
            }
        }
        .animation(isShown ? reveal : Self.fadeOut, value: isShown)
        .padding(.horizontal, .XL)
    }
}
