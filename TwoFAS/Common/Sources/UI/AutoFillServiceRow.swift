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

/// A service in the AutoFill list: its icon, name and account. Never its code.
public struct AutoFillServiceRow: View {
    private static let iconSize: CGFloat = 36
    private static let badgeWidth: CGFloat = 4
    
    @Environment(\.colorScheme)
    private var colorScheme
    
    private let service: AutoFillService
    
    public init(service: AutoFillService) {
        self.service = service
    }
    
    public var body: some View {
        HStack(spacing: .ML) {
            Capsule()
                .fill(service.badgeColor.color(for: colorScheme))
                .frame(width: Self.badgeWidth)
                .padding(.vertical, .S)
            
            ServiceIconView(icon: icon, dimension: Self.iconSize)
            
            VStack(alignment: .leading, spacing: .XS) {
                Text(service.name)
                    .textStyle(.headline)
                    .foregroundStyle(AppColor.labelsPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                
                if let account {
                    Text(account)
                        .textStyle(.footnote)
                        .foregroundStyle(AppColor.labelsSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, .L)
        .frame(minHeight: .normal)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(.isButton)
    }
    
    private var account: String? {
        guard let account = service.account, !account.isEmpty else { return nil }
        return account
    }
    
    private var icon: IconDetails {
        switch service.iconType {
        case .brand: .brand(iconTypeID: service.iconTypeID)
        case .label: .label(title: service.labelTitle, tintColor: service.labelColor)
        }
    }
    
    private var accessibilityText: String {
        var parts = [service.name]
        if let account {
            parts.append(account)
        }
        if service.badgeColor != .default {
            parts.append(T.Voiceover.badgeColor(service.badgeColor.localizedName))
        }
        if service.iconType == .label, !service.labelTitle.isEmpty {
            parts.append(service.labelTitle)
        }
        return parts.joined(separator: ", ")
    }
}
