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

import UIKit
import Data

@Observable
final class BackupMenuPresenter {
    var sections: [BackupMenuSection] = []
    /// What the frame with the error that ended the backup says; `nil` when there is nothing to show
    private(set) var syncErrorMessage: String?
    
    /// How long the frame stays after a new sync cleared the error. A sync that fails at once (no access to
    /// iCloud) brings the next error within this time: the frame then only changes what it says, instead of
    /// starting to disappear and coming back.
    @ObservationIgnored var syncErrorHideDelay: TimeInterval = 0.7
    @ObservationIgnored private var pendingSyncErrorHide: DispatchWorkItem?

    private let flowController: BackupMenuFlowControlling
    let interactor: BackupMenuModuleInteracting

    var dateFormatter: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        return dateFormatter
    }()

    init(flowController: BackupMenuFlowControlling, interactor: BackupMenuModuleInteracting) {
        self.flowController = flowController
        self.interactor = interactor
        interactor.reload = { [weak self] in self?.reload() }

        let center = NotificationCenter.default
        center.addObserver(
            self,
            selector: #selector(handleAppBecomeActive),
            name: .refreshTabContent,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(handleSyncDate),
            name: .syncCompletedSuccessfuly,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(handleSyncErrorChanged),
            name: .syncErrorDidChange,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func viewWillAppear() {
        interactor.startMonitoring()
        reload()
        cancelPendingSyncErrorHide()
        syncErrorMessage = interactor.syncError?.description

        if interactor.openBackupExportOnAppear {
            interactor.setOpenBackupExportOnAppear(false)
            handleSelection(.exportFile)
        }
    }

    func viewWillDisappear() {
        interactor.stopMonitoring()
    }

    func handleSelection(_ action: BackupNavigationAction) {
        switch action {
        case .importFile:
            flowController.toFileImport()
        case .exportFile:
            guard interactor.exportEnabled else { return }
            flowController.toFileExport()
        case .manageAppleWatch:
            flowController.toManageAppleWatch()
        case .manageBackup:
            guard interactor.isCloudBackupSynced else { return }
            flowController.toManageBackup()
        case .advanced:
            flowController.toAdvanced()
        case .reloadKeys:
            interactor.reloadKeys()
        case .disableAndForgetAll:
            interactor.disableAndForgetAll()
            reload()
        }
    }

    func handleToggle(_ toggle: BackupNavigationToggle) {
        switch toggle {
        case .backup:
            interactor.toggleBackup()
        }
    }
    
    /// The error is about keys that are missing: there is a screen that says what can be done about it
    var canResolveSyncError: Bool {
        switch interactor.syncError {
        case .encryptionError(.missingSystemKey), .encryptionError(.missingUserKey),
                .encryptionError(.missingAllKeys):
            true
        default:
            false
        }
    }
    
    /// The button of the frame: the main screen checks the backup again and shows what can be done about the keys
    func handleResolveSyncError() {
        NotificationCenter.default.post(name: .syncKeyProblemResolutionRequested, object: nil)
    }
    
    /// The "X" of the frame: the error is forgotten – and the badges with it
    func handleDismissSyncError() {
        cancelPendingSyncErrorHide()
        // Hidden first: clearing announces the change, which has nothing left to hide then
        syncErrorMessage = nil
        interactor.clearSyncError()
    }
}

private extension BackupMenuPresenter {
    func reload() {
        sections = buildMenu()
    }

    @objc func handleAppBecomeActive() {
        reload()
    }

    @objc func handleSyncDate() {
        reload()
    }
    
    @objc func handleSyncErrorChanged() {
        cancelPendingSyncErrorHide()
        if let syncError = interactor.syncError {
            syncErrorMessage = syncError.description
            return
        }
        guard syncErrorMessage != nil else { return }
        let hide = DispatchWorkItem { [weak self] in
            guard let self, interactor.syncError == nil else { return }
            syncErrorMessage = nil
        }
        pendingSyncErrorHide = hide
        DispatchQueue.main.asyncAfter(deadline: .now() + syncErrorHideDelay, execute: hide)
    }
    
    func cancelPendingSyncErrorHide() {
        pendingSyncErrorHide?.cancel()
        pendingSyncErrorHide = nil
    }
}
