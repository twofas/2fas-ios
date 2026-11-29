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

import Foundation

extension BackupMenuPresenter {
    func buildMenu() -> [BackupMenuSection] {
        var footer = "\(T.Backup.sectionDescription)"
        if interactor.iCloudState != .disabledAvailable {
            let state = interactor.iCloudState.description
            let dateStr: String = {
                if let date = interactor.syncSuccessDate {
                    return dateFormatter.string(from: date)
                }
                return "-"
            }()
            let encryption: String = switch interactor.backupEncryption {
            case .system: T.Backup.encryptionSystemKey
            case .user: T.Backup.encryptionPassword
            case nil: "-"
            }
            footer.append(
                "\n\n\(T.Backup.state) \(state)\n\(T.Backup.encryption) \(encryption)"
                + "\n\(T.backupSettingsSyncTitle): \(dateStr)"
            )
        }
        
        var mainCells: [BackupMenuCell] = [
            .init(
                title: T.Backup.icloudSync,
                accessory: .init(
                    kind: .backup,
                    isOn: interactor.isBackupOn,
                    isActive: interactor.isBackupAvailable
                )
            )
        ]
        
        if interactor.isBackupOn {
            mainCells.append(
                .init(
                    title: T.Backup.manageTitle,
                    action: .manageBackup,
                    isEnabled: interactor.isCloudBackupSynced
                )
            )
        }
        
        let cloudBackup = BackupMenuSection(
            title: T.Backup.cloudBackup,
            cells: mainCells,
            footer: footer
        )
        
        let exportEnabled = interactor.exportEnabled
        var fileCells: [BackupMenuCell] = [
            .init(
                title: T.Backup.import,
                action: .importFile
            )
        ]
        if interactor.isBackupAllowed {
            fileCells.append(
                .init(
                    title: T.Backup.export,
                    action: .exportFile,
                    isEnabled: exportEnabled
                )
            )
        }
        let fileBackup = BackupMenuSection(
            title: T.Backup.fileBackup,
            cells: fileCells,
            footer: T.Backup.fileBackupOfflineTitle
        )
        
        let cloudBackupPairWatch = BackupMenuSection(
            title: T.Backup.managePairedWatchesTitle,
            cells: [
                .init(
                    title: T.Backup.managePairedWatchesTitleShort,
                    action: .manageAppleWatch
                )
            ],
            footer: T.Backup.managePairedWatchesFooter
        )
        
        var menu: [BackupMenuSection] = []
        
        if interactor.isBackupAllowed {
            menu.append(cloudBackup)
        }
        
        menu.append(fileBackup)
        
        if interactor.isCloudBackupConnected && interactor.isBackupAllowed {
            if interactor.encryptionTypeIsUser && interactor.isCloudBackupSynced {
                menu.append(cloudBackupPairWatch)
            }
        }
        
        var advancedSection = BackupMenuSection(
            cells: [
                .init(
                    title: T.Settings.advanced,
                    action: .advanced,
                    isEnabled: true
                )
            ],
        )
        
        #if DEV
            advancedSection.cells.append(.init(title: "[DEBUG] Reload Keys", action: .reloadKeys))
            advancedSection.cells.append(
                .init(title: "[DEBUG] Disable Sync & Forget All", action: .disableAndForgetAll)
            )
        #endif
        menu.append(advancedSection)
                
        return menu
    }
}
