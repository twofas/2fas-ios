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

import SwiftUI
import Common

struct QRCodeDisplayView: View {
    @ObservedObject var presenter: QRCodeDisplayPresenter
    
    var body: some View {
        NavigationStack {
            Image(uiImage: presenter.qrCodeImage)
                .frame(width: presenter.qrCodeImage.size.width, height: presenter.qrCodeImage.size.height)
                .padding(.horizontal, .XXL)
                .padding(.bottom, .XXXXXL)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
                .navigationBarTitleDisplayMode(.inline)
                // The screen stays white for scanning, so the bar lets it through on iOS 18 too.
                .toolbarBackground(.hidden, for: .navigationBar)
                .closeToolbar {
                    presenter.onClose()
                }
        }
        .onAppear {
            presenter.viewDidAppear()
        }
    }
}
