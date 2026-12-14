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

public enum PINDotsAnimation {
    public static let fillDuration: TimeInterval = 0.12
}

public struct PINDots: View {
    @Environment(\.isEnabled)
    private var isEnabled
    
    private let size: CGFloat = 16
    let count: Int
    @Binding
    var enteredCount: Int

    public init(count: Int, enteredCount: Binding<Int>) {
        self.count = count
        self._enteredCount = enteredCount
    }

    public var body: some View {
        HStack(spacing: .XXXL) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .frame(width: size, height: size)
                    .foregroundStyle({ () -> AppColor in
                        if isEnabled {
                            if index < enteredCount {
                                return .labelsPrimary
                            } else {
                                return .labelsQuaternary
                            }
                        } else {
                            return AppColor.graysGray5
                        }
                    }())
            }
        }
        .animation(.easeInOut(duration: PINDotsAnimation.fillDuration), value: enteredCount)
        .frame(maxWidth: .infinity)
        .frame(height: size)
    }
}
