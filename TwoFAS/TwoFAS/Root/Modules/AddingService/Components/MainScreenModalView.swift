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

struct MainScreenModalView<Content: View, Footer: View>: View {
    private let ipadMaxWidth: CGFloat = 480
    
    let onClose: () -> Void
    
    let title: String
    let subtitle: String
    
    @ViewBuilder
    let content: () -> Content
    
    @ViewBuilder
    let footer: () -> Footer
    
    var body: some View {
        AdaptiveReadableContainer(
            ipadMaxWidth: ipadMaxWidth
        ) {
            VStack(spacing: .L) {
                HStack(spacing: .zero) {
                    Spacer()
                    TFLiquidGlassSymbolButton(symbol: .close) {
                        onClose()
                    }
                }
                
                header()
                
                content()
                
                footer()
                    .padding(.bottom, .XL)
            }
        }
        .background {
            RoundedRectangle(.extraLarge)
                .foregroundStyle(.backgroundsPrimary)
                .shadow(.glass)
        }
        .overlay {
            RoundedRectangle(.extraLarge)
                .stroke(.bordersVibrant, lineWidth: 1)
        }
        .environment(\.colorScheme, .dark)
    }
    
    @ViewBuilder
    private func header() -> some View {
        VStack(spacing: .XS) {
            Text(title)
                .textStyle(.headline)
                .foregroundStyle(.labelsPrimary)
                .fixedSize(horizontal: false, vertical: true)
            
            Text(subtitle)
                .multilineTextAlignment(.center)
                .textStyle(.subheadline)
                .foregroundStyle(.labelsSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, .XXXXXXXL)
    }
}
