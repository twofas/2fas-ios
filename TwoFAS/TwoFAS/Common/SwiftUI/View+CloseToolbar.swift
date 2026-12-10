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
import Common

extension View {
    func closeToolbar(action: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .topBarLeading) {
                if #available(iOS 26, *) {
                    Button(action: action) {
                        Image(icon: .xmark)
                    }
                } else {
                    Button(action: action) {
                        Image(icon: .xmark)
                    }
                    .tint(.accentsBrand)
                }
            }
        }
    }

    /// Keeps the navigation bar in place while the content scrolls. On a short screen (the
    /// iPhone Duo front display) the system otherwise minimizes the bar on scroll, taking the
    /// title and the trailing action (Pair, Save) away while the keyboard scrolls a form.
    @ViewBuilder
    func navigationBarStaysOnScroll() -> some View {
        if #available(iOS 27.0, *) {
            toolbarMinimizationBehavior(.never, for: .navigationBar)
        } else {
            self
        }
    }
}
