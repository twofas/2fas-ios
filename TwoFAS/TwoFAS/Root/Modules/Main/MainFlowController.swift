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
import Common
import Data

protocol MainFlowControllerParent: AnyObject {}

protocol MainFlowControlling: AnyObject {
    func toAuthRequestFetch()
    func toClearAuthList()
    func toAuthorize(for tokenRequestID: String)
    func toSecretSyncError(_ serviceName: String)
    func toOpenFileImport(url: URL)
    func toSetupSplit()
    func toSetPIN()
    
    func toMigrationToNewestVersion()
    func toiCloudIsEncryptedByUser()
    func toiCloudIsEncryptedBySystemError()
    func toiCloudIsEncryptedBySystemSwitch(switchKey: @escaping () -> Void)
    func toNeverVersionOfiCloud()
    /// Shows what the sync wanted to show while something else was on the screen
    func retryPendingSyncScreen()
    /// The sync works again – what it couldn't show earlier doesn't apply any more
    func dropPendingSyncScreen()
    func toMigrationEndedSuccessfuly()
    func toMigrationError(_ error: CloudState.NotAvailableReason)
    /// - Returns: `false` when it couldn't be shown now – something else is presented.
    @discardableResult
    func toCantCreateEncryptionElements() -> Bool
    /// - Returns: `false` when it couldn't be shown now – something else is presented.
    @discardableResult
    func toUnreadableRecords() -> Bool
    /// - Returns: `false` when it couldn't be shown now – something else is presented.
    @discardableResult
    func toMissingKey(_ error: CloudState.NotAvailableReason.EncryptionError) -> Bool
    /// - Returns: `false` when it couldn't be shown now – something else is presented.
    @discardableResult
    func toMissingSystemKey() -> Bool
}

enum SyncAlerts {
    static func cloudEncryptedBySystemError() -> UIAlertController {
        message(title: T.Backup.cloudErrorTitle, message: T.Backup.cloudErrorMissingSystemKeyContent)
    }
    
    static func cloudEncryptedBySystemSwitch(switchKey: @escaping () -> Void) -> UIAlertController {
        let alertController = UIAlertController(
            title: T.Backup.cloudErrorTitle,
            message: T.Backup.cloudErrorMismatchKeyContent,
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: T.Backup.cloudSwitchSystemKey, style: .default) { _ in
            switchKey()
        })
        alertController.addAction(UIAlertAction(title: T.Backup.cloudTurnBackupOff, style: .default))
        return alertController
    }
    
    static func newerVersionOfCloud() -> UIAlertController {
        message(title: T.NewVersion.newVersionTitle, message: T.Backup.cloudErrorNewVersionContent)
    }
    
    static func cantCreateEncryptionElements() -> UIAlertController {
        message(title: T.Commons.error, message: T.Backup.cantCreateKeysMsg)
    }
    
    static func unreadableRecords() -> UIAlertController {
        message(title: T.Backup.cloudErrorTitle, message: T.Backup.unreadableRecordsMsg)
    }
    
    private static func message(title: String, message: String) -> UIAlertController {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: T.Commons.ok, style: .default))
        return alertController
    }
}

final class MainFlowController: FlowController {
    private var authRequestsFlowController: AuthRequestsFlowControllerChild?
    
    private weak var parent: MainFlowControllerParent?
    private weak var naviViewController: UINavigationController!
    private var galleryViewController: UIViewController?
    private var importer: ImporterOpenFileHeadlessFlowController?
    
    private var syncMigrationHandler: ((MigrationResult) -> Void)?
    private weak var migrationToNewestVersionScreen: UIViewController?
    /// The screen that asks for the password of the backup, while it's shown
    private weak var passwordScreen: UIViewController?
    /// A screen or an alert of the sync that couldn't be shown – something else was presented. Tried again when
    /// the main screen is visible (`retryPendingSyncScreen`); only the last one counts.
    private var pendingSyncScreen: (() -> Void)?
    
    static func showAsRoot(
        in viewController: UIViewController,
        parent: MainFlowControllerParent
    ) -> MainViewController {
        let view = MainViewController()
        let flowController = MainFlowController(viewController: view)
        flowController.parent = parent
        flowController.authRequestsFlowController = AuthRequestsFlowController.create(parent: flowController)
        let interactor = ModuleInteractorFactory.shared.mainModuleInteractor()
        let presenter = MainPresenter(
            flowController: flowController,
            interactor: interactor
        )
        view.presenter = presenter
        presenter.view = view
        
        viewController.addChild(view)
        viewController.view.addSubview(view.view)
        view.view.pinToParent()
        view.didMove(toParent: viewController)
        
        return view
    }
}

extension MainFlowController {
    var viewController: MainViewController { _viewController as! MainViewController }
}

extension MainFlowController: MainFlowControlling {
    func toSetupSplit() {
        MainTabFlowController.showAsRoot(in: viewController, parent: self)
    }
    func toAuthRequestFetch() {
        authRequestsFlowController?.refresh()
    }
    
    func toClearAuthList() {
        authRequestsFlowController?.clearList()
    }
    
    func toAuthorize(for tokenRequestID: String) {
        authRequestsFlowController?.authorizeFromApp(for: tokenRequestID)
    }
    
    func toSecretSyncError(_ serviceName: String) {
        let alert = AlertControllerDismissFlow(
            title: T.Commons.error,
            message: T.Backup.incorrectSecret(serviceName),
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: T.Commons.ok, style: .cancel, handler: nil))
        _viewController.present(alert, animated: true, completion: nil)
    }
    
    func toOpenFileImport(url: URL) {
        importer = ImporterOpenFileHeadlessFlowController.present(on: _viewController, parent: self, url: url)
    }
    
    // MARK: - MDM requriments
    
    func toSetPIN() {
        NewPINNavigationFlowController.present(on: viewController, parent: self)
    }
    
    func toMigrationToNewestVersion() {
        guard viewController.presentedViewController == nil else { return }
        syncMigrationHandler = SyncMigrationToNewestVersionFlowController.showAsRoot(in: _viewController, parent: self)
        migrationToNewestVersionScreen = _viewController.presentedViewController
    }
    
    func toiCloudIsEncryptedByUser() {
        if let migrationScreen = migrationToNewestVersionScreen,
           _viewController.presentedViewController === migrationScreen {
            syncMigrationHandler = nil
            _viewController.dismiss(animated: true) { [weak self] in
                self?.toiCloudIsEncryptedByUser()
            }
            return
        }
        if let passwordScreen, _viewController.presentedViewController === passwordScreen {
            // Asked for again while it's on the screen (a wrong password) – nothing to show later
            return
        }
        guard canPresentSyncScreen(orRetry: { [weak self] in self?.toiCloudIsEncryptedByUser() }) else { return }
        syncMigrationHandler = EncryptedByUserPasswordSyncFlowController.showAsRoot(in: viewController, parent: self)
        passwordScreen = _viewController.presentedViewController
    }
    
    func toiCloudIsEncryptedBySystemError() {
        let alertController = SyncAlerts.cloudEncryptedBySystemError()
        guard canPresentSyncScreen(orRetry: { [weak self] in self?.toiCloudIsEncryptedBySystemError() })
        else { return }
        
        viewController.present(alertController, animated: true, completion: nil)
    }
    
    func toiCloudIsEncryptedBySystemSwitch(switchKey: @escaping () -> Void) {
        let alertController = SyncAlerts.cloudEncryptedBySystemSwitch(switchKey: switchKey)
        guard canPresentSyncScreen(orRetry: { [weak self] in
            self?.toiCloudIsEncryptedBySystemSwitch(switchKey: switchKey)
        }) else { return }
        
        viewController.present(alertController, animated: true, completion: nil)
    }
    
    func toNeverVersionOfiCloud() {
        let alertController = SyncAlerts.newerVersionOfCloud()
        guard canPresentSyncScreen(orRetry: { [weak self] in self?.toNeverVersionOfiCloud() }) else { return }
        
        viewController.present(alertController, animated: true, completion: nil)
    }
    
    func retryPendingSyncScreen() {
        guard let pending = pendingSyncScreen, viewController.presentedViewController == nil else { return }
        pendingSyncScreen = nil
        pending()
    }
    
    func dropPendingSyncScreen() {
        pendingSyncScreen = nil
    }
    
    /// `false` when something else is presented – `retry` is kept for when the main screen is visible again
    private func canPresentSyncScreen(orRetry retry: @escaping () -> Void) -> Bool {
        guard viewController.presentedViewController == nil else {
            pendingSyncScreen = retry
            return false
        }
        pendingSyncScreen = nil
        return true
    }
    
    func toMigrationEndedSuccessfuly() {
        syncMigrationHandler?(.success)
    }
    
    func toMigrationError(_ error: CloudState.NotAvailableReason) {
        syncMigrationHandler?(.error(error))
    }

    @discardableResult
    func toCantCreateEncryptionElements() -> Bool {
        presentInPlaceOfMigrationScreen { [weak self] in
            self?.viewController.present(SyncAlerts.cantCreateEncryptionElements(), animated: true, completion: nil)
        }
    }

    @discardableResult
    func toUnreadableRecords() -> Bool {
        presentInPlaceOfMigrationScreen { [weak self] in
            self?.viewController.present(SyncAlerts.unreadableRecords(), animated: true, completion: nil)
        }
    }

    @discardableResult
    func toMissingKey(_ error: CloudState.NotAvailableReason.EncryptionError) -> Bool {
        presentInPlaceOfMigrationScreen { [weak self] in
            guard let self else { return }
            MissingKeyFlowController.present(on: viewController, parent: self, kind: .encryptionError(error))
        }
    }

    /// The sync stopped on a problem with the keys, which has a screen of its own. The screen of the migration
    /// would wait for a result that never comes – it makes room for the one that says what to do.
    /// - Returns: `false` when something else is presented – nothing can be shown now.
    private func presentInPlaceOfMigrationScreen(_ present: @escaping () -> Void) -> Bool {
        if let migrationScreen = migrationToNewestVersionScreen,
           _viewController.presentedViewController === migrationScreen {
            syncMigrationHandler = nil
            _viewController.dismiss(animated: true, completion: present)
            return true
        }
        guard viewController.presentedViewController == nil else { return false }
        present()
        return true
    }

    @discardableResult
    func toMissingSystemKey() -> Bool {
        guard viewController.presentedViewController == nil else { return false }
        MissingKeyFlowController.present(on: viewController, parent: self, kind: .localSystemKey)
        return true
    }
}

extension MainFlowController: MissingKeyFlowControllerParent {
    func missingKeyClose() {
        _viewController.dismiss(animated: true) { [weak self] in
            self?.viewController.presenter.handleMissingSystemKeyPending()
        }
    }

    func missingKeyResolved() {
        _viewController.dismiss(animated: true) { [weak self] in
            self?.viewController.presenter.handleMissingKeyResolved()
        }
    }
}

extension MainFlowController: SyncMigrationToNewestVersionFlowControllerParent {
    func closeMigrationToNewestVersion() {
        syncMigrationHandler = nil
        _viewController.dismiss(animated: true)
    }
}

extension MainFlowController: EncryptedByUserPasswordSyncFlowControllerParent {
    func closeEncryptedByUser() {
        syncMigrationHandler = nil
        _viewController.dismiss(animated: true) { [weak self] in
            self?.viewController.presenter.handleMissingSystemKeyPending()
        }
    }
}

extension MainFlowController: ImporterOpenFileHeadlessFlowControllerParent {
    func importerCloseOnSucessfulImport() {
        handleImporterClose()
    }
    
    func importerClose() {
        handleImporterClose()
    }
    
    private func handleImporterClose() {
        viewController.dismiss(animated: true) { [weak self] in
            NotificationCenter.default.post(name: .servicesWereUpdated, object: nil)
            self?.importer = nil
        }
    }
}

extension MainFlowController: AuthRequestsFlowControllerParent {
    func authRequestAskUserForAuthorization(auth: WebExtensionAwaitingAuth, pair: PairedAuthRequest?) {
        guard viewController.presentedViewController == nil else { return }
        AskForAuthFlowController.present(on: viewController, parent: self, auth: auth, pair: pair)
    }
}

extension MainFlowController: AskForAuthFlowControllerParent {
    func askForAuthAllow(auth: WebExtensionAwaitingAuth, pair: PairedAuthRequest) {
        viewController.dismiss(animated: true) { [weak self] in
            self?.authRequestsFlowController?.authorize(auth: auth, pair: pair)
        }
    }
    
    func askForAuthDidSelectService(_ serviceData: ServiceData, auth: WebExtensionAwaitingAuth, save: Bool) {
        viewController.dismiss(animated: true) { [weak self] in
            self?.authRequestsFlowController?.didSelectService(serviceData, auth: auth, save: save)
        }
    }
    
    func askForAuthDeny(tokenRequestID: String) {
        viewController.dismiss(animated: true) { [weak self] in
            self?.authRequestsFlowController?.skip(for: tokenRequestID)
        }
    }
}

extension MainFlowController: MainSplitFlowControllerParent {
    func navigationSwitchedToTokens() {
        toAuthRequestFetch()
    }
    
    func navigationSwitchedToSettings() {
        viewController.presenter.handleSwitchedToSettings()
    }
    
    func navigationSwitchedToSettingsExternalImport() {
        viewController.presenter.handleSwitchToExternalImport()
    }
    
    func navigationSwitchedToSettingsBackup() {
        viewController.presenter.handleSwitchToBackup()
    }
    
    func navigationSwitchedToSettingsTrash() {
        viewController.presenter.handleSwitchToTrash()
    }

    func navigationToGoogleImport(data: GoogleScanData) {
        guard viewController.presentedViewController == nil else { return }
        GoogleImportFlowController.present(on: viewController, parent: self, data: data)
    }
}

extension MainFlowController: GoogleImportFlowControllerParent {
    func googleImportClose() {
        viewController.dismiss(animated: true)
    }

    func googleImportDidImport(count: Int) {
        viewController.dismiss(animated: true) {
            NotificationCenter.default.post(name: .servicesWereUpdated, object: nil)
        }
    }
}

extension MainFlowController: NewPINNavigationFlowControllerParent {
    func pinGathered(with PIN: String, pinType: PINType) {
        viewController.presenter.handleSavePIN(PIN, pinType: pinType)
        viewController.dismiss(animated: true) { [weak viewController] in
            viewController?.presenter.handleViewIsVisible()
        }
    }
}
