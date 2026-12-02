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
import Common
import Storage
import Data

final class TokensPresenter {
    enum State {
        case normal
        case edit
    }
    
    private var currentState: State = .normal
    private var searchPhrase: String?
    private var isSearching = false
    private var changeRequriesTokenRefresh = false
    private var serviceWasCreated: ServiceData?
    
    // Scroll to after adding functionality
    private var focusOnService: ServiceData?
    private var focusOnSection: SectionData?
    
    private var lastActiveSearchFocusDate: Date?
    
    weak var view: TokensViewControlling?
    
    private let interactor: TokensModuleInteracting
    private let flowController: TokensPlainFlowControlling
    
    var isMainOnlyCategory: Bool { interactor.isMainOnlyCategory }
    var hasUnreadNews: Bool { interactor.hasUnreadNews }

    var listStyle: ListStyle {
        interactor.currentListStyle
    }
    
    var trashedServicesCount: Int {
        interactor.trashedServicesCount
    }
    
    var syncStatus: TokensSyncStatus? {
        interactor.syncStatus
    }
    
    init(flowController: TokensPlainFlowControlling, interactor: TokensModuleInteracting) {
        self.flowController = flowController
        self.interactor = interactor
        
        interactor.linkAction = { [weak self] in self?.handleLinkAction($0) }
        interactor.syncStatusChanged = { [weak self] in self?.view?.updateSyncStatus() }
    }
    
    deinit {
        interactor.stopCounters()
    }
}

extension TokensPresenter {
    // MARK: - Sort Type
    var shouldAnimate: Bool {
        interactor.shouldAnimate
    }
    
    var count: Int { interactor.count }
    
    var selectedSortType: SortType {
        interactor.selectedSortType
    }
    
    func handleSetSortType(_ sortType: SortType) {
        Log("TokensPresenter - handleSetSortType: \(sortType)")
        interactor.setSortType(sortType)
        reloadData()
    }
    
    // MARK: - App events
    
    func viewWillAppear() {
        Log("TokensPresenter - viewWillAppear")
        interactor.startSyncStatusMonitoring()
        interactor.sync()
        appActiveActions()
        updateNewsIcon()
        checkPendingAllServicesRemovedAlert()
    }
    
    func handleAppDidBecomeActive() {
        Log("TokensPresenter - handleAppDidBecomeActive")
        appActiveActions()
        checkPendingAllServicesRemovedAlert()
    }
    
    func vaultWasMigrated() {
        Log("TokensPresenter - vaultWasMigrated")
        appActiveActions()
    }
    
    func handleAppUnlocked() {
        Log("TokensPresenter - handleAppUnlocked")
        appActiveActions()
        checkPendingAllServicesRemovedAlert()
    }

    func handleAllServicesRemovedAlert() {
        flowController.toAllServicesRemoved { [weak self] in
            self?.interactor.clearAllServicesRemovedPending()
        }
    }
    
    func handleAppBecomesInactive() {
        Log("TokensPresenter - handleAppBecomesInactive appState=\(UIApplication.shared.applicationState.rawValue)")
        interactor.stopCounters()
        // willResignActive can be transient — e.g. the biometry overlay being torn down
        // right after unlock fires it while the app is still .active, which would close
        // a freshly focused active search. Real backgrounding re-runs this handler via
        // didEnterBackground with a non-active state, so search teardown happens there.
        if UIApplication.shared.applicationState != .active {
            view?.stopSearch()
            if isSearching {
                handleClearSearchPhrase()
            }
        }
        if currentState == .edit {
            handleLeaveEditMode()
        }
    }
    
    // MARK: - External Actions
    
    func handleSectionsUpdated() {
        reloadData()
    }
    
    func handleNewData() {
        changeRequriesTokenRefresh = true
        reloadData()
    }
    
    func handleLinkAction(_ linkAction: TokensLinkAction) {
        Log("TokensPresenter - handleLinkAction")
        switch linkAction {
        case .codeAlreadyExists: flowController.toDuplicatedCode { [weak self] in
            self?.handleAddStoredCode()
        } cancel: { [weak self] in
            self?.handleClearStoredCode()
        }
        case .shouldAddCode(let descriptionText): flowController.toShowShouldAddCode(with: descriptionText)
        case .newData: handleNewData()
        case .shouldRename(let currentName, let secret):
            flowController.toShouldRenameService(currentName: currentName, secret: secret)
        case .incorrectCode:
            flowController.toIncorrectCode()
        case .serviceWasCreaded(let serviceData):
            reloadData()
            flowController.toServiceWasCreated(serviceData)
        #if DEBUG
        case .twoFASWebExtensionPairing(let extensionID, let wasUserAskedAboutPush):
            if wasUserAskedAboutPush {
                flowController.toTwoFASWebExtensionPairing(for: extensionID)
            } else {
                flowController.toPushPermissions(for: extensionID)
            }
        #endif
        }
    }
    
    func handleRenameService(newName: String, secret: Secret) {
        Log("TokensPresenter - handleRenameService")
        interactor.renameService(newName: newName, secret: secret)
        handleNewData()
    }
    
    func handleCancelRenaming(secret: Secret) {
        Log("TokensPresenter - handleCancelRenaming")
        interactor.cancelRenaming(secret: secret)
    }
    
    func handleClearStoredCode() {
        Log("TokensPresenter - handleClearStoredCode")
        interactor.clearStoredCode()
    }
    
    func handleAddStoredCode() {
        Log("TokensPresenter - handleAddStoredCode")
        interactor.addStoredCode()
        handleNewData()
    }
    
    func handleExternalAction(_ actions: Set<TokensExternalAction>) {
        Log("TokensPresenter - handleExternalAction")
        if actions.contains(.newData) {
            handleNewData()
        }
        if let data = actions.first(where: { $0.addedServiceData != nil }) {
            self.serviceWasCreated = data.addedServiceData
            handleNewData()
        }
        if actions.contains(.finishedFlow) {
            guard let serviceWasCreated else { return }
            flowController.toServiceWasCreated(serviceWasCreated)
            self.serviceWasCreated = nil
        }
        if actions.contains(.sync) {
            interactor.sync()
        }
    }
    
    func handleServicesWereUpdated(modified _: [Secret]?, deleted _: [Secret]?) {
        interactor.servicesWereUpdated()
        handleNewData()
    }
    
    func handleGoogleAuthImport(_ codes: [Code]) {
        guard !codes.isEmpty else { return }
        AppEventLog(.importGoogleAuth)
        interactor.addCodes(codes)
        handleNewData()
        flowController.toShowSummmary(count: codes.count)
    }

    func handleLastPassImport(_ codes: [Code]) {
        guard !codes.isEmpty else { return }
        AppEventLog(.importLastPass)
        interactor.addCodes(codes)
        handleNewData()
        flowController.toShowSummmary(count: codes.count)
    }
    
    // MARK: - Actions
    func handleImportExternalFile() {
        Log("TokensPresenter - handleImportExternalFile")
        flowController.toFileImport()
    }
    
    func handleShowHelp() {
        Log("TokensPresenter - handleShowHelp")
        flowController.toHelp()
    }
    
    func handleActiveSearchShouldFocus() {
        guard interactor.isActiveSearchEnabled, showSearchBar else { return }
        let now = Date()
        if let last = lastActiveSearchFocusDate, now.timeIntervalSince(last) < 0.3 {
            return
        }
        lastActiveSearchFocusDate = now
        view?.focusSearchBar()
    }
    
    // MARK: - Search
    
    var showSearchBar: Bool {
        count > 0 && currentState == .normal
    }
    
    func handleSetSearchPhrase(_ phrase: String) {
        Log("TokensPresenter - handleSetSearchPhrase")
        self.searchPhrase = phrase
        isSearching = true
        reloadData()
    }
    
    func handleClearSearchPhrase() {
        Log("TokensPresenter - handleClearSearchPhrase")
        self.searchPhrase = nil
        isSearching = false
        reloadData()
    }
    
    // MARK: - Menu
    
    var enableMenu: Bool { currentState == .normal }
    var canMoveItems: Bool { currentState == .normal && !isSearching && !interactor.isSortingEnabled }

    func handleMenuEnded() {
        view?.unlockBars()
    }
    
    func canMoveServiceUp(_ serviceData: ServiceData) -> Bool {
        interactor.canServiceMoveUp(serviceData: serviceData) && canMoveItems
    }
    
    func canMoveServiceDown(_ serviceData: ServiceData) -> Bool {
        interactor.canServiceMoveDown(serviceData: serviceData) && canMoveItems
    }
    
    func handleMoveServiceUp(_ serviceData: ServiceData) {
        interactor.moveServiceUp(serviceData: serviceData)
        reloadData()
    }
    
    func handleMoveServiceDown(_ serviceData: ServiceData) {
        interactor.moveServiceDown(serviceData: serviceData)
        reloadData()
    }
    
    // MARK: - Drag & Drop
    
    var shouldAddCustomPreview: Bool { currentState == .normal }
    var canDragAndDrop: Bool { currentState == .edit && !isSearching && !interactor.isSortingEnabled }
    var enableDragAndDropOnStart: Bool { UIDevice.isiPad }
    
    func handleDragItem(for serviceData: ServiceData) -> UIDragItem? {
        let itemProvider = NSItemProvider(object: itemProviderObject(for: serviceData))
        let dragItem = UIDragItem(itemProvider: itemProvider)
        dragItem.localObject = serviceData
        
        return dragItem
    }
    
    func handleDragSessionWillBegin() {
        view?.lockBars()
    }
    
    func handleDragSessionDidEnd() {
        view?.unlockBars()
    }
    
    // MARK: - State change
    
    func handleEnterEditMode() {
        Log("TokensPresenter - handleEnterEditMode")
        setCurrentState(.edit)
    }
    
    func handleLeaveEditMode() {
        Log("TokensPresenter - handleLeaveEditMode")
        setCurrentState(.normal)
        view?.unlockBars()
    }
    
    func handleUserTapped(on serviceData: ServiceData) {
        Log("TokensPresenter - handleUserTapped")
        switch currentState {
        case .edit:
            Log("TokensPresenter - handleUserTapped - edit")
            flowController.toShowEditingService(with: serviceData, freshlyAdded: false, gotoIconEdit: false)
        case .normal:
            Log("TokensPresenter - handleUserTapped - normal")
            handleCopyToken(from: serviceData)
        }
    }
    
    func handleMoveService(_ serviceData: ServiceData, from: IndexPath, to: IndexPath, newSection: SectionData?) {
        guard currentState == .edit, from != to else { return }
        interactor.moveService(
            serviceData,
            from: from,
            to: to,
            newSection: newSection
        )
        
        handleDragSessionDidEnd()
        
        reloadData()
    }
    
    // MARK: - Sections
    
    func handleShowSectionCreation() {
        Log("TokensPresenter - handleShowSectionCreation")
        flowController.toCreateSection { [weak self] name in
            self?.focusOnSection = self?.interactor.createSection(with: name)
            self?.reloadData()
        }
    }
    
    func handleToggleCollapseAction(with section: TokensSection) {
        interactor.toggleCollapseSection(section)
        reloadData()
    }
    
    func handleMoveDown(_ section: TokensSection) {
        Log("TokensPresenter - handleMoveDown")
        interactor.moveDown(section)
        reloadData()
    }
    
    func handleMoveUp(_ section: TokensSection) {
        Log("TokensPresenter - handleMoveUp")
        interactor.moveUp(section)
        reloadData()
    }
    
    func handleRename(_ section: TokensSection) {
        Log("TokensPresenter - handleRename")
        flowController.toRenameSection(current: section.title ?? T.Tokens.myTokens) { [weak self] name in
            self?.interactor.rename(section, with: name)
            self?.reloadData()
        }
    }
    
    func handleShowSectionDeleteQuestion(_ section: TokensSection) {
        Log("TokensPresenter - handleShowSectionDeleteQuestion")
        flowController.toAskDeleteSection { [weak self] in
            Log("TokensPresenter - handleShowSectionDeleteQuestion - deleting")
            self?.interactor.delete(section)
            self?.reloadData()
        }
    }

    // MARK: - Services
    
    func handleAddService() {
        Log("TokensPresenter - handleAddService - toAddService")
        flowController.toAddService()
    }

    func handleAddServiceQuickActionIfNeeded() {
        guard interactor.openAddServiceOnAppear else { return }
        interactor.setOpenAddServiceOnAppear(false)
        handleAddService()
    }

    func shouldFocusSearchOnQuickAction() -> Bool {
        guard interactor.focusSearchOnAppear else { return false }
        interactor.setFocusSearchOnAppear(false)
        return true
    }
    
    func handleEditService(_ serviceData: ServiceData) {
        Log("TokensPresenter - handleEditService")
        flowController.toShowEditingService(with: serviceData, freshlyAdded: false, gotoIconEdit: false)
    }
    
    func handleDeleteService(_ serviceData: ServiceData) {
        Log("TokensPresenter - handleDeleteService")
        flowController.toDeleteService(serviceData: serviceData)
    }
    
    func handleCopyToken(from serviceData: ServiceData) {
        Log("TokensPresenter - handleCopyToken")
        
        switch interactor.copyToken(from: serviceData) {
        case .current:
            view?.copyToken()
        case .next:
            view?.copyNextToken()
        default: break
        }
    }
    
    func handleFocusOnService(_ serviceData: ServiceData) {
        focusOnService = serviceData
        reloadData()
    }
    
    // MARK: - Timer and Counter support
    
    func handleRegisterTOTP(_ consumer: TokenTimerConsumer) {
        interactor.registerTOTP(consumer)
    }
    
    func handleRemoveTOTP(_ consumer: TokenTimerConsumer) {
        interactor.removeTOTP(consumer)
    }
    
    func handleRegisterHOTP(_ consumer: TokenCounterConsumer) {
        interactor.registerHOTP(consumer)
    }
    
    func handleRemoveHOTP(_ consumer: TokenCounterConsumer) {
        interactor.removeHOTP(consumer)
    }
    
    func handleEnableHOTPCounter(for secret: Secret) {
        interactor.enableHOTPCounter(for: secret)
    }
    
    func handleUnlockTOTP(for consumer: TokenTimerConsumer) {
        interactor.unlockTOTPConsumer(consumer)
    }
    
    func handleShowNotifications() {
        flowController.toNotifications()
    }
    
    func handleRefreshNewsStatus() {
        updateNewsIcon()
    }
}

extension TokensPresenter {
    func passCellCancel() {
        interactor.markPassPromoCellAsSeen()
        reloadData()
    }
    
    func passCellGoToStore() {
        interactor.markPassPromoCellAsNavigated()
        flowController.toPassStore()
    }
    
    func goToTrash() {
        flowController.toTrash()
    }
}

private extension TokensPresenter {
    func checkPendingAllServicesRemovedAlert() {
        guard interactor.allServicesRemovedPending else { return }
        NotificationCenter.default.post(name: .allServicesRemovedAlertShouldBeShown, object: nil)
    }

    func appActiveActions() {
        updateEditStateButton()
        updateNewsIcon()
        changeDragAndDropIfNecessary(enable: false)
        changeRequriesTokenRefresh = true
        reloadData()
        
        guard !interactor.isAppLocked else { return }
        interactor.handleURLIfNecessary()
    }
    
    func updateEditStateButton() {
        guard !isSearching else {
            view?.updateEditState(using: .none)
            return
        }
        switch currentState {
        case .edit:
            view?.updateEditState(using: mapCancelState(hasServices: interactor.hasServices))
        case .normal:
            view?.updateEditState(using: mapEditState(hasServices: interactor.hasServices))
        }
    }
    
    func setCurrentState(_ currentState: State) {
        self.currentState = currentState
        
        updateEditStateButton()
        
        switch currentState {
        case .normal:
            changeDragAndDropIfNecessary(enable: false)
            changeRequriesTokenRefresh = true
            reloadData()
            interactor.sync()
            if showSearchBar {
                view?.addSearchBar()
            }
            
        case .edit:
            view?.removeSearchBar()
            changeDragAndDropIfNecessary(enable: true)
            reloadData()
        }
    }
    
    func changeDragAndDropIfNecessary(enable: Bool) {
        guard interactor.isiPhone else { return }
        if enable {
            view?.enableDragging()
        } else {
            view?.disableDragging()
        }
    }
    
    func itemProviderObject(for serviceData: ServiceData) -> NSItemProviderWriting {
        if currentState == .edit {
            return serviceData.summarizeDescription as NSString
        } else {
            let provider = GridViewItemProviderWriting(serviceData: serviceData)
            provider.tokenForService = { [weak self] in
                self?.interactor.copyTokenValue(from: serviceData) ?? T.Commons.error
            }
            return provider
        }
    }
    
    func reloadData() {
        let currentServices = interactor.categoryData
        interactor.fetchData(phrase: searchPhrase)
        let newServices = interactor.categoryData
        
        let newServiceIndexPath: IndexPath? = {
            if let focusOnService {
                let indexPath = newServices.indexPath(of: focusOnService)
                self.focusOnService = nil
                return indexPath
            }
            if let focusOnSection {
                let indexPath = newServices.indexPath(of: focusOnSection)
                self.focusOnSection = nil
                return indexPath
            }
            return nil
        }()
        
        if interactor.hasServices {
            updateNaviIcons()
            view?.showList()
            
            if Set<CategoryData>(currentServices) != Set<CategoryData>(newServices) || changeRequriesTokenRefresh {
                interactor.reloadTokens()
            }
            updateEditStateButton()

            if let newServiceIndexPath {
                interactor.openSection(newServiceIndexPath.section)
            }

            let snapshot = interactor.createSnapshot(
                state: currentState.transform,
                isSearching: isSearching
            )
            view?.reloadData(newSnapshot: snapshot, scrollTo: newServiceIndexPath)
        } else {
            if !isSearching && currentState == .edit {
                setCurrentState(.normal)
            }
            updateNaviIcons()
            interactor.stopCounters()
            updateEditStateButton()

            if isSearching {
                view?.showSearchEmptyScreen()
            } else {
                view?.showEmptyScreen()
            }
            view?.reloadData(newSnapshot: interactor.emptySnapshot, scrollTo: nil)
        }
                
        changeRequriesTokenRefresh = false
    }
    
    func mapButtonStateFor(_ currentState: State, isFirst: Bool) -> TokensViewControllerAddState {
        switch (currentState, isFirst) {
        case (.edit, _):
            return .none
        case (.normal, true):
            return .firstTime
        case (.normal, false):
            return .normal
        }
    }
    
    func mapCancelState(hasServices: Bool) -> TokensViewControllerEditState {
        if hasServices {
            return .cancel
        } else {
            return .none
        }
    }
    
    func mapEditState(hasServices: Bool) -> TokensViewControllerEditState {
        if hasServices {
            return .edit
        } else {
            return .none
        }
    }
    
    func updateNewsIcon() {
        updateNaviIcons()
        interactor.fetchNews { [weak self] in
            self?.updateNaviIcons()
        }
    }
    
    private func updateNaviIcons() {
        if interactor.hasServices {
            view?.updateNaviIcons(
                using: mapButtonStateFor(currentState, isFirst: false),
                hasUnreadNews: hasUnreadNews
            )
        } else {
            view?.updateNaviIcons(
                using: mapButtonStateFor(currentState, isFirst: !isSearching),
                hasUnreadNews: hasUnreadNews
            )
        }
    }
}

private extension TokensPresenter.State {
    var transform: TokensModuleInteractorState {
        switch self {
        case .normal: return .normal
        case .edit: return .edit
        }
    }
}
