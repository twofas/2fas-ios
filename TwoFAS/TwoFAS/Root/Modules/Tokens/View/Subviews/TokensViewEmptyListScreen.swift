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

import SwiftUI
import Common

// MARK: - Model

final class TokensEmptyListModel: ObservableObject {
    @Published var trashCount: Int = 0
    @Published var syncStatus: TokensSyncStatus?

    var pairNewService: Callback?
    var importFromExternalService: Callback?
    var help: Callback?
    var goToTrashAction: Callback?

    func setItemsInTrashCount(_ count: Int) {
        trashCount = count
    }

    func setSyncStatus(_ status: TokensSyncStatus?) {
        guard syncStatus != status else { return }
        syncStatus = status
    }
}

// MARK: - Empty list screen

struct TokensEmptyListView: View {
    @ObservedObject
    var model: TokensEmptyListModel

    var body: some View {
        VStack(spacing: .zero) {
            if let syncStatus = model.syncStatus {
                AdaptiveReadableContainer(
                    ipadMaxWidth: Theme.Metrics.componentWidth,
                    verticalMargin: .zero
                ) {
                    SyncStatusCard(status: syncStatus)
                }
                .padding(.top, .XL)
                .transition(.opacity)
            } else if model.trashCount > 0 {
                AdaptiveReadableContainer(
                    ipadMaxWidth: Theme.Metrics.componentWidth,
                    verticalMargin: .zero
                ) {
                    TrashWarningCard(count: model.trashCount) {
                        model.goToTrashAction?()
                    }
                }
                .padding(.top, .XL)
            }

            Spacer(minLength: Spacing.M.value)

            AdaptiveReadableContainer(
                iphoneMaxWidth: Theme.Metrics.componentWidth,
                ipadMaxWidth: Theme.Metrics.componentWidth,
                verticalMargin: .zero
            ) {
                VStack(spacing: .XXXXXL) {
                    TFInfoContent(
                        icon: .systemImage(.qrcode),
                        title: T.Tokens.emptyListTitle,
                        description: T.Introduction.descriptionTitle
                    )

                    VStack(spacing: .XL) {
                        TFButton(
                            T.Introduction.pairNewService,
                            variant: .borderedProminent,
                            size: .large,
                            applyGlass: true
                        ) {
                            model.pairNewService?()
                        }

                        TFButton(
                            T.Introduction.importExternalApp,
                            variant: .borderless,
                            size: .large
                        ) {
                            model.importFromExternalService?()
                        }
                    }
                }
            }

            Spacer(minLength: Spacing.M.value)

            Button {
                model.help?()
            } label: {
                Text(T.Introduction.whatToDo)
                    .foregroundStyle(.labelsPrimary)
                    .textStyle(.subheadline, .emphasized)
                    .padding(.horizontal, .ML)
                    .padding(.vertical, .S)
                    .background {
                        RoundedRectangle(.medium)
                            .foregroundStyle(.fillsTertiary)
                    }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.backgroundsPrimary)
        .minimumBottomSpacing(.XXXXXXL)
        .animation(.easeInOut(duration: Theme.Animations.Timing.quick), value: model.syncStatus)
    }
}

// MARK: - Sync status card

private struct SyncStatusCard: View {
    let status: TokensSyncStatus

    var body: some View {
        HStack(alignment: .center, spacing: .L) {
            icon
                .frame(width: Spacing.XXXL.value)

            VStack(alignment: .leading, spacing: .S) {
                Text(T.Backup.icloudSyncStatus)
                    .textStyle(.body, .emphasized)
                    .foregroundStyle(.labelsPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text(summary)
                    .textStyle(.footnote)
                    .foregroundStyle(.labelsSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.XL)
        .background(
            RoundedRectangle(.large)
                .stroke(AppColor.bordersPrimary, lineWidth: 1.5)
        )
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var icon: some View {
        switch status {
        case .syncing:
            TFSpinner(tint: .accentsBlue)
        case .error:
            Image(icon: .exclamationmarkIcloudFill)
                .textStyle(.title3)
                .foregroundStyle(.accentsBrand)
        }
    }

    private var summary: String {
        switch status {
        case .syncing: T.Backup.syncStatusProgress
        case .error(let description): "\(T.Commons.error): \(description)"
        }
    }
}

// MARK: - Trash warning card

private struct TrashWarningCard: View {
    let count: Int
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: .XXL) {
            HStack(alignment: .center, spacing: .L) {
                Image(icon: .trashFill)
                    .textStyle(.title3)
                    .foregroundStyle(.accentsBlue)

                VStack(alignment: .leading, spacing: .S) {
                    Text(T.Tokens.emptyScreenTrashedTitle)
                        .textStyle(.body, .emphasized)
                        .foregroundStyle(.labelsPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(summary)
                        .textStyle(.footnote)
                        .foregroundStyle(.labelsSecondary)
                }
            }
            
            TFButton(
                T.Commons.goToTrash,
                variant: .borderedSecondary,
                size: .medium,
                action: action
            )
        }
        .padding(.XL)
        .background(
            RoundedRectangle(.large)
                .stroke(AppColor.bordersPrimary, lineWidth: 1.5)
        )
    }

    private var summary: AttributedString {
        let raw = T.Tokens.emptyScreenInTrash(count)
        return (try? AttributedString(markdown: raw)) ?? AttributedString(raw)
    }
}
