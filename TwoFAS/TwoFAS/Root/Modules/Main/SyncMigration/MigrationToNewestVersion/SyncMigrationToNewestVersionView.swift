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

struct SyncMigrationToNewestVersionView: View {
    @ObservedObject
    var presenter: SyncMigrationToNewestVersionPresenter
    
    var body: some View {
        NavigationStack {
            Group {
                if presenter.isMigrating || presenter.migrationFailureReason != nil {
                    progress
                } else {
                    success
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var progress: some View {
        TFInfoView(
            icon: .systemImage(.exclamationmarkIcloud, bounces: true),
            title: T.Backup.migrationTitle,
            subtitle: T.Backup.migrationSubtitle,
            description: T.Backup.migrationDescription,
            buttons: {
                if presenter.isMigrating {
                    TFLoadingView(title: T.Backup.syncStatusProgress)
                    if presenter.canLeaveWhileMigrating {
                        TFButton(T.Commons.close, variant: .bordered, size: .large) {
                            presenter.close()
                        }
                    }
                } else if let migrationFailureReason = presenter.migrationFailureReason {
                    VStack {
                        TFFailureView(title: T.Backup.enterPasswordFailure(migrationFailureReason.description))
                        doneButton
                    }
                }
            }
        )
    }
    
    /// The upgrade is over – nothing says "in progress" any more, only that it worked
    private var success: some View {
        AdaptiveReadableContainer(verticalMargin: .zero) {
            VStack(alignment: .center) {
                Spacer()
                TFSuccessView(title: T.Commons.successEx)
                Spacer()
                doneButton
            }
        }
        .minimumBottomSpacing()
        .background(.backgroundsPrimaryElevated)
    }
    
    private var doneButton: some View {
        TFButton(T.Commons.done, variant: .borderedProminent, size: .large) {
            presenter.close()
        }
    }
}
