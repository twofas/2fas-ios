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
import Common

final class MainPresenter {
    weak var view: MainViewControlling?
    
    private let flowController: MainFlowControlling
    private let interactor: MainModuleInteracting
    
    private var handlingViewIsVisible = false
    /// The encryption problems of the backup the user has seen in this launch. The sync reports a problem every
    /// time it stops on it; the screen is shown once.
    private var presentedEncryptionErrors: [CloudState.NotAvailableReason.EncryptionError] = []
    private var isMissingSystemKeyPending = false

    init(flowController: MainFlowControlling, interactor: MainModuleInteracting) {
        self.flowController = flowController
        self.interactor = interactor
        interactor.secretSyncError = { [weak flowController] in flowController?.toSecretSyncError($0) }
        
        interactor.showMigrationToNewestVersion = { [weak flowController] in
            flowController?.toMigrationToNewestVersion()
        }
        interactor.showiCloudIsEncryptedByUser = { [weak flowController] in
            flowController?.toiCloudIsEncryptedByUser()
        }
        interactor.showiCloudIsEncryptedBySystemError = { [weak flowController] in
            flowController?.toiCloudIsEncryptedBySystemError()
        }
        interactor.showiCloudIsEncryptedBySystemSwitch = { [weak self, weak flowController] in
            flowController?.toiCloudIsEncryptedBySystemSwitch { [weak self] in
                self?.interactor.switchCloudEncryptionToSystemKey()
            }
        }
        interactor.showNeverVersionOfiCloud = { [weak flowController] in
            flowController?.toNeverVersionOfiCloud()
        }
        interactor.migrationEndedSuccessfuly = { [weak flowController] in
            flowController?.toMigrationEndedSuccessfuly()
        }
        interactor.migrationError = { [weak flowController] error in
            flowController?.toMigrationError(error)
        }
        interactor.showCantCreateEncryptionElements = { [weak self] in
            self?.presentEncryptionError(.cantCreateEncryptionElements)
        }
        interactor.showMissingKey = { [weak self] error in
            self?.presentEncryptionError(error)
        }
        interactor.showMissingSystemKey = { [weak self] in
            self?.isMissingSystemKeyPending = true
            self?.handleMissingSystemKeyPending()
        }
    }
    
    func viewDidLoad() {
        interactor.initialize()
        flowController.toSetupSplit()
    }
    
    func viewWillAppear() {
       viewIsVisible()
       consumePendingQuickAction()
    }

    func handleQuickActionRequested() {
        consumePendingQuickAction()
    }
    
    func handleSwitchToSetupPIN() {
        view?.navigateToViewPath(.settings(option: .security))
    }
    
    func handleSwitchToTokens() {
        view?.navigateToViewPath(.main)
    }

    func handleSwitchToBrowserExtension() {
        view?.navigateToViewPath(.settings(option: .browserExtension))
    }
    
    func handleSwitchToExternalImport() {
        view?.navigateToViewPath(.settings(option: .transfer))
    }
    
    func handleSwitchToBackup() {
        view?.navigateToViewPath(.settings(option: .backup))
    }
    
    func handleSwitchToTrash() {
        view?.navigateToViewPath(.settings(option: .trash))
    }
    
    func handleSwitchedToSettings() {
        view?.settingsTabActive()
    }
    
    func handleClearAuthList() {
        flowController.toClearAuthList()
    }
    
    func handleRefreshAuthList() {
        guard !interactor.isAppLocked else { return }
        handleAuthRequest()
    }
    
    func handleAuthorize(for tokenRequestID: String) {
        Log("Main Presenter: handling authorize action for token request ID")
        guard !interactor.isAppLocked && interactor.isBrowserExtensionAllowed else { return }
        flowController.toAuthorize(for: tokenRequestID)
    }
    
    func handleOpenFile() {
        guard !interactor.isAppLocked, let url = interactor.checkForImport() else { return }
        flowController.toOpenFileImport(url: url)
        interactor.clearImportedFileURL()
    }
    
    func handleViewIsVisible() {
        viewIsVisible()
        consumePendingQuickAction()
    }
    
    func handleSyncCompletedSuccessfuly() {
        interactor.saveSuccessSync()
        flowController.dropPendingSyncScreen()
    }
    
    func handleClearSyncCompletedSuccessfuly() {
        interactor.clearSavesuccessSync()
    }

    func handleAllServicesRemoved() {
        interactor.markAllServicesRemovedAsPending()
        NotificationCenter.default.post(name: .allServicesRemovedAlertShouldBeShown, object: nil)
    }

    func handleSavePIN(_ PIN: String, pinType: PINType) {
        interactor.savePIN(PIN, ofType: pinType)
    }

    func handleMissingKeyResolved() {
        // When the problem comes back, it's a new one
        presentedEncryptionErrors = []
        interactor.enableBackup()
        handleMissingSystemKeyPending()
    }

    func handleMissingSystemKeyPending() {
        guard isMissingSystemKeyPending, !interactor.isAppLocked else { return }
        guard interactor.usesLocalSystemKey else {
            isMissingSystemKeyPending = false
            return
        }
        if flowController.toMissingSystemKey() {
            isMissingSystemKeyPending = false
        }
    }
}

private extension MainPresenter {
    func consumePendingQuickAction() {
        guard !interactor.isAppLocked, let action = interactor.takeQuickAction() else { return }
        switch action {
        case .support:
            view?.navigateToViewPath(.settings(option: .about))
        case .backup:
            interactor.setOpenBackupExportOnAppear(true)
            view?.navigateToViewPath(.settings(option: .backup))
        case .pair:
            interactor.setOpenAddServiceOnAppear(true)
            view?.navigateToViewPath(.main)
            NotificationCenter.default.post(name: .quickActionTokensRequested, object: nil)
        case .search:
            interactor.setFocusSearchOnAppear(true)
            view?.navigateToViewPath(.main)
            NotificationCenter.default.post(name: .quickActionTokensRequested, object: nil)
        }
    }

    func viewIsVisible() {
        guard !interactor.isAppLocked && !handlingViewIsVisible else { return }
        handlingViewIsVisible = true
        interactor.setNotificationGroupID()
        interactor.applyMDMRules()
        interactor.checkForCompanionApp()
        if interactor.shouldSetPasscode {
            flowController.toSetPIN()
        } else if let url = interactor.checkForImport() {
            flowController.toOpenFileImport(url: url)
            interactor.clearImportedFileURL()
            handlingViewIsVisible = false
        } else {
            handleAuthRequest()
            handlingViewIsVisible = false
            // What the sync stopped on while the app was locked or something else was on the screen
            interactor.reportCurrentSyncProblem()
            if interactor.isBackupStopped {
                flowController.retryPendingSyncScreen()
            } else {
                // The backup works again or was turned off since – what it wanted to show doesn't apply
                flowController.dropPendingSyncScreen()
            }
            handleMissingSystemKeyPending()
        }
    }

    func presentEncryptionError(_ error: CloudState.NotAvailableReason.EncryptionError) {
        guard !interactor.isAppLocked, !presentedEncryptionErrors.contains(error) else { return }
        let presented = switch error {
        case .cantCreateEncryptionElements: flowController.toCantCreateEncryptionElements()
        case .missingSystemKey, .missingUserKey, .missingAllKeys: flowController.toMissingKey(error)
        case .unreadableRecords: flowController.toUnreadableRecords()
        }
        if presented {
            presentedEncryptionErrors.append(error)
        }
    }
    
    func handleAuthRequest() {
        if interactor.isBrowserExtensionAllowed {
            flowController.toAuthRequestFetch()
        }
    }
}
