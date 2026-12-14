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
import Content

enum TokensModuleInteractorState {
    case normal
    case edit
}

/// iCloud sync status shown on the empty list in the first session after the introduction, until the first
/// successful sync
enum TokensSyncStatus: Equatable {
    case syncing
    case error(description: String)
}

protocol TokensModuleInteracting: AnyObject {
    var emptySnapshot: NSDiffableDataSourceSnapshot<TokensSection, TokenCell> { get }
    var trashedServicesCount: Int { get }
    /// `nil` when the status shouldn't be shown
    var syncStatus: TokensSyncStatus? { get }
    var syncStatusChanged: Callback? { get set }
    func startSyncStatusMonitoring()
    var isiPhone: Bool { get }
    var hasServices: Bool { get }
    var count: Int { get }
    var isSortingEnabled: Bool { get }
    var selectedSortType: SortType { get }
    var categoryData: [CategoryData] { get }
    var linkAction: ((TokensLinkAction) -> Void)? { get set }
    var isMainOnlyCategory: Bool { get }
    var isActiveSearchEnabled: Bool { get }
    var currentListStyle: ListStyle { get }
    var shouldAnimate: Bool { get }
    var isAppLocked: Bool { get }
    
    func servicesWereUpdated()
    func sync()
    func enableHOTPCounter(for secret: Secret)
    func stopCounters()
    func setSortType(_ sortType: SortType)
    func createSection(with name: String) -> SectionData?
    func toggleCollapseSection(_ section: TokensSection)
    func openSection(_ sectionOffset: Int)
    func moveDown(_ section: TokensSection)
    func moveUp(_ section: TokensSection)
    func rename(_ section: TokensSection, with title: String)
    func delete(_ section: TokensSection)
    func moveService(_ service: ServiceData, from old: IndexPath, to new: IndexPath, newSection: SectionData?)
    func copyToken(from serviceData: ServiceData) -> TokensModuleInteractor.TokenValueType?
    func copyTokenValue(from serviceData: ServiceData) -> String?
    func registerTOTP(_ consumer: TokenTimerConsumer)
    func removeTOTP(_ consumer: TokenTimerConsumer)
    func unlockTOTPConsumer(_ consumer: TokenTimerConsumer)
    func registerHOTP(_ consumer: TokenCounterConsumer)
    func removeHOTP(_ consumer: TokenCounterConsumer)
    func fetchData(phrase: String?)
    func reloadTokens()
    func createSnapshot(
        state: TokensModuleInteractorState, isSearching: Bool
    ) -> NSDiffableDataSourceSnapshot<TokensSection, TokenCell>
    func checkCameraPermission(completion: @escaping (Bool) -> Void)
    func addCodes(_ codes: [Code])
    // MARK: Links
    func handleURLIfNecessary()
    func clearStoredCode()
    func addStoredCode()
    func renameService(newName: String, secret: Secret)
    func cancelRenaming(secret: Secret)
    // MARK: News
    var hasUnreadNews: Bool { get }
    func fetchNews(completion: @escaping () -> Void)
    // MARK: Move service
    func canServiceMoveUp(serviceData: ServiceData) -> Bool
    func canServiceMoveDown(serviceData: ServiceData) -> Bool
    func moveServiceUp(serviceData: ServiceData)
    func moveServiceDown(serviceData: ServiceData)
    // MARK: Pass promo cell
    func markPassPromoCellAsSeen()
    func markPassPromoCellAsNavigated()
    // MARK: Sync alerts
    var allServicesRemovedPending: Bool { get }
    func clearAllServicesRemovedPending()
    // MARK: Quick Action
    var openAddServiceOnAppear: Bool { get }
    func setOpenAddServiceOnAppear(_ value: Bool)
    var focusSearchOnAppear: Bool { get }
    func setFocusSearchOnAppear(_ value: Bool)
}

final class TokensModuleInteractor {
    enum TokenValueType {
        case current
        case next
    }
    var isAppLocked: Bool {
        rootInteractor.isAuthenticationRequired
    }
    private enum TokenTimeType {
        case current(TokenValue)
        case next(TokenValue)
    }
    
    private let daysTillPassCellPresentation = 90
    
    private let appearanceInteractor: AppearanceInteracting
    private let serviceDefinitionsInteractor: ServiceDefinitionInteracting
    private let serviceInteractor: ServiceListingInteracting
    private let serviceModifyInteractor: ServiceModifyInteracting
    private let sortInteractor: SortInteracting
    private let tokenInteractor: TokenInteracting
    private let sectionInteractor: SectionInteracting
    private let notificationsInteractor: NotificationInteracting
    private let cloudBackupInteractor: CloudBackupStateInteracting
    private let cameraPermissionInteractor: CameraPermissionInteracting
    private let linkInteractor: LinkInteracting
    private let widgetsInteractor: WidgetsInteracting
    private let newCodeInteractor: NewCodeInteracting
    private let newsInteractor: NewsInteracting
    private let rootInteractor: RootInteracting
    private let localNotificationFetchInteractor: LocalNotificationFetchInteracting
    private let appInfoInteractor: AppInfoInteracting
    private let trashInteractor: TrashingServiceInteracting
    private let appStateInteractor: AppStateInteracting
    private let mdmInteractor: MDMInteracting
    private let autoFillInteractor: AutoFillInteracting

    private(set) var categoryData: [CategoryData] = []
    
    private var hasUnreadLocalNotification = false
    private var isMonitoringSyncStatus = false
    private var hasSyncSucceeded = false
    
    var linkAction: ((TokensLinkAction) -> Void)?
    var syncStatusChanged: Callback?
    
    init(
        appearanceInteractor: AppearanceInteracting,
        serviceDefinitionsInteractor: ServiceDefinitionInteracting,
        serviceInteractor: ServiceListingInteracting,
        serviceModifyInteractor: ServiceModifyInteracting,
        sortInteractor: SortInteracting,
        tokenInteractor: TokenInteracting,
        sectionInteractor: SectionInteracting,
        notificationsInteractor: NotificationInteracting,
        cloudBackupInteractor: CloudBackupStateInteracting,
        cameraPermissionInteractor: CameraPermissionInteracting,
        linkInteractor: LinkInteracting,
        widgetsInteractor: WidgetsInteracting,
        newCodeInteractor: NewCodeInteracting,
        newsInteractor: NewsInteracting,
        rootInteractor: RootInteracting,
        localNotificationFetchInteractor: LocalNotificationFetchInteracting,
        appInfoInteractor: AppInfoInteracting,
        trashInteractor: TrashingServiceInteracting,
        appStateInteractor: AppStateInteracting,
        mdmInteractor: MDMInteracting,
        autoFillInteractor: AutoFillInteracting
    ) {
        self.appearanceInteractor = appearanceInteractor
        self.serviceDefinitionsInteractor = serviceDefinitionsInteractor
        self.serviceInteractor = serviceInteractor
        self.serviceModifyInteractor = serviceModifyInteractor
        self.sortInteractor = sortInteractor
        self.tokenInteractor = tokenInteractor
        self.sectionInteractor = sectionInteractor
        self.notificationsInteractor = notificationsInteractor
        self.cloudBackupInteractor = cloudBackupInteractor
        self.cameraPermissionInteractor = cameraPermissionInteractor
        self.linkInteractor = linkInteractor
        self.widgetsInteractor = widgetsInteractor
        self.newCodeInteractor = newCodeInteractor
        self.newsInteractor = newsInteractor
        self.rootInteractor = rootInteractor
        self.localNotificationFetchInteractor = localNotificationFetchInteractor
        self.appInfoInteractor = appInfoInteractor
        self.trashInteractor = trashInteractor
        self.appStateInteractor = appStateInteractor
        self.mdmInteractor = mdmInteractor
        self.autoFillInteractor = autoFillInteractor

        setupLinkInteractor()
    }
}

extension TokensModuleInteractor: TokensModuleInteracting {
    var emptySnapshot: NSDiffableDataSourceSnapshot<TokensSection, TokenCell> {
        NSDiffableDataSourceSnapshot<TokensSection, TokenCell>()
    }
    
    var trashedServicesCount: Int {
        trashInteractor.listTrashedServices().count
    }
    
    var syncStatus: TokensSyncStatus? {
        guard isSyncStatusVisible, !hasSyncSucceeded else { return nil }
        switch cloudBackupInteractor.iCloudState {
        case .unknown, .enabled(sync: .syncing): return .syncing
        case .enabled(sync: .synced): return nil
        case .disabledNotAvailable(let reason): return .error(description: reason.description)
        case .disabledAvailable: return nil // turned off by the user
        }
    }
    
    func startSyncStatusMonitoring() {
        guard isSyncStatusVisible, !isMonitoringSyncStatus else { return }
        isMonitoringSyncStatus = true
        cloudBackupInteractor.stateChanged = { [weak self] in self?.handleSyncStateChange() }
        cloudBackupInteractor.startMonitoring()
    }
    
    var isiPhone: Bool {
        !UIDevice.isiPad
    }
    
    var canBeDragged: Bool {
        sortInteractor.canDrag
    }
    
    var hasServices: Bool {
        count > 0
    }
    
    var count: Int {
        categoryData.flatMap { $0.services }.count
    }
    
    func sync() {
        cloudBackupInteractor.synchronizeBackup()
    }
    
    var isMainOnlyCategory: Bool {
        categoryData.contains(where: { $0.section == nil }) && categoryData.count == 1
    }
    
    var isActiveSearchEnabled: Bool {
        appearanceInteractor.isActiveSearchEnabled
    }
    
    var currentListStyle: ListStyle {
        appearanceInteractor.selectedListStyle
    }
    
    var shouldAnimate: Bool {
        appearanceInteractor.shouldAnimate
    }
    
    // MARK: - Links
    
    func handleURLIfNecessary() {
        linkInteractor.handleURLIfNecessary()
    }
    
    func clearStoredCode() {
        linkInteractor.clearStoredCode()
    }
    
    func addStoredCode() {
        linkInteractor.addStoredCode()
    }
    
    func renameService(newName: String, secret: Secret) {
        linkInteractor.renameService(newName: newName, secret: secret)
    }
    
    func cancelRenaming(secret: Secret) {
        linkInteractor.cancelRenaming(secret: secret)
    }
    
    // MARK: - Camera permissions
    
    func checkCameraPermission(completion: @escaping (Bool) -> Void) {
        if cameraPermissionInteractor.isCameraAvailable == false {
            completion(false)
            return
        }
        cameraPermissionInteractor.checkPermission { value in
            completion(value)
        }
    }
    
    // MARK: - Tokens
    
    func enableHOTPCounter(for secret: Secret) {
        tokenInteractor.unlockCounter(for: secret)
    }
    
    func stopCounters() {
        tokenInteractor.stopTimers()
        tokenInteractor.lockAllConsumers()
    }
    
    func copyToken(from serviceData: ServiceData) -> TokenValueType? {
        guard let token = tokenTypeForService(serviceData) else { return nil }
        switch token {
        case .current(let tokenValue):
            copyToken(tokenValue)
            return .current
        case .next(let tokenValue):
            copyNextToken(tokenValue)
            return .next
        }
    }
    
    func copyTokenValue(from serviceData: ServiceData) -> String? {
        guard let token = tokenTypeForService(serviceData) else { return nil }
        switch token {
        case .current(let tokenValue):
            return tokenValue
        case .next(let tokenValue):
            return tokenValue
        }
    }
    
    func addCodes(_ codes: [Code]) {
        newCodeInteractor.addCodes(codes)
    }
    
    // MARK: - Move
    
    func canServiceMoveUp(serviceData: ServiceData) -> Bool {
        let indexes = getIndexesFor(serviceData)
        guard let sectionOrder = indexes.0, let serviceOrder = indexes.1  else { return false }
        
        if sectionOrder == 0 && serviceOrder == 0 {
            return false
        }
        return true
    }
    
    func canServiceMoveDown(serviceData: ServiceData) -> Bool {
        let indexes = getIndexesFor(serviceData)
        guard let sectionOrder = indexes.0, let serviceOrder = indexes.1  else { return false }
        
        if sectionOrder == categoryData.count - 1,
           let services = categoryData[safe: sectionOrder]?.services,
           serviceOrder == services.count - 1 {
            return false
        }
        return true
    }
    
    func moveServiceUp(serviceData: ServiceData) {
        let indexes = getIndexesFor(serviceData)
        guard let sectionOrder = indexes.0, let serviceOrder = indexes.1  else { return }
        
        guard canServiceMoveUp(serviceData: serviceData) else { return }
        
        if serviceOrder > 0 {
            moveService(
                serviceData,
                from: IndexPath(row: serviceOrder, section: sectionOrder),
                to: IndexPath(row: serviceOrder - 1, section: sectionOrder),
                newSection: categoryData[safe: sectionOrder]?.section
            )
        } else {
            let catData = categoryData[safe: sectionOrder - 1]
            let newSection = catData?.section
            let count = catData?.services.count ?? 0
            let newServiceOrder = count == 0 ? 0 : count
            moveService(
                serviceData,
                from: IndexPath(row: serviceOrder, section: sectionOrder),
                to: IndexPath(row: newServiceOrder, section: sectionOrder - 1),
                newSection: newSection
            )
        }
    }
    
    func moveServiceDown(serviceData: ServiceData) {
        let indexes = getIndexesFor(serviceData)
        guard let sectionOrder = indexes.0, let serviceOrder = indexes.1  else { return }
        
        guard canServiceMoveDown(serviceData: serviceData) else { return }
        
        let count = categoryData[safe: sectionOrder]?.services.count ?? 1
        if serviceOrder == count - 1 {
            guard let nextCatData = categoryData[safe: sectionOrder + 1] else { return }
            
            let newServiceOrder = 0
            
            moveService(
                serviceData,
                from: IndexPath(row: serviceOrder, section: sectionOrder),
                to: IndexPath(row: newServiceOrder, section: sectionOrder + 1),
                newSection: nextCatData.section
            )
        } else {
            moveService(
                serviceData,
                from: IndexPath(row: serviceOrder, section: sectionOrder),
                to: IndexPath(row: serviceOrder + 1, section: sectionOrder),
                newSection: categoryData[safe: sectionOrder]?.section
            )
        }
    }
    
    private func getIndexesFor(_ serviceData: ServiceData) -> (Int?, Int?) {
        var sectionOrder: Int?
        var serviceOrder: Int?
        
        for (sectionIndex, section) in categoryData.enumerated() {
            for (serviceIndex, service) in section.services.enumerated() {
                if service.secret == serviceData.secret {
                    sectionOrder = sectionIndex
                    serviceOrder = serviceIndex
                    break
                }
            }
        }
        
        return (sectionOrder, serviceOrder)
    }
    
    // MARK: - Sort type
    
    var isSortingEnabled: Bool {
        sortInteractor.currentSort != .manual
    }
    
    var selectedSortType: SortType {
        sortInteractor.currentSort
    }
    
    func setSortType(_ sortType: SortType) {
        sortInteractor.setSort(sortType)
    }
    
    // MARK: - Section
    
    func createSection(with name: String) -> SectionData? {
        AppEventLog(.groupAdd)
        return sectionInteractor.create(with: name)
    }
    
    func toggleCollapseSection(_ section: TokensSection) {
        let toggleValue = !section.isCollapsed
        if let sectionData = section.sectionData {
            sectionInteractor.collapse(sectionData, isCollapsed: toggleValue)
        } else {
            sectionInteractor.setSectionZeroIsCollapsed(toggleValue)
        }
    }
    
    func openSection(_ sectionOffset: Int) {
        guard let category = categoryData[safe: sectionOffset] else { return }
        if let sectionData = category.section {
            sectionInteractor.collapse(sectionData, isCollapsed: false)
        } else {
            sectionInteractor.setSectionZeroIsCollapsed(false)
        }
    }
    
    func moveDown(_ section: TokensSection) {
        guard let sectionData = section.sectionData else { return }
        sectionInteractor.moveDown(sectionData)
    }
    
    func moveUp(_ section: TokensSection) {
        guard let sectionData = section.sectionData else { return }
        sectionInteractor.moveUp(sectionData)
    }
    
    func rename(_ section: TokensSection, with title: String) {
        if section.isNilSection {
            // The default name is kept unset, so it follows the language of the app
            sectionInteractor.setSectionZeroTitle(title == T.Tokens.myTokens ? nil : title)
            return
        }
        guard let sectionData = section.sectionData else { return }
        sectionInteractor.rename(sectionData, newTitle: title)
    }
    
    func delete(_ section: TokensSection) {
        guard let sectionData = section.sectionData else { return }
        AppEventLog(.groupRemove)
        sectionInteractor.delete(sectionData)
    }
    
    // MARK: - Service
    
    func servicesWereUpdated() {
        widgetsInteractor.reload()
        autoFillInteractor.reconcile()
    }
    
    func moveService(_ service: ServiceData, from old: IndexPath, to new: IndexPath, newSection: SectionData?) {
        let oldRow = old.row
        let newRow = new.row
        
        sectionInteractor.move(service: service, from: oldRow, to: newRow, newSection: newSection)
    }
    
    // MARK: - Timer and Counter support
    
    func registerTOTP(_ consumer: TokenTimerConsumer) {
        tokenInteractor.registerTOTP(consumer)
    }
    
    func removeTOTP(_ consumer: TokenTimerConsumer) {
        tokenInteractor.removeTOTP(consumer)
    }
    
    func registerHOTP(_ consumer: TokenCounterConsumer) {
        tokenInteractor.registerHOTP(consumer)
    }
    
    func unlockTOTPConsumer(_ consumer: TokenTimerConsumer) {
        tokenInteractor.unlockTOTPConsumer(consumer)
    }
    
    func removeHOTP(_ consumer: TokenCounterConsumer) {
        tokenInteractor.removeHOTP(consumer)
    }
    
    // MARK: - Data rendering
    
    func fetchData(phrase: String?) {
        if let p = phrase, !p.isEmpty {
            let ids = serviceDefinitionsInteractor
                .findServicesByTagOrIssuer(p, exactMatch: false, useTags: true)
                .map({ $0.serviceTypeID })
            categoryData = sectionInteractor.findServices(for: p, sort: sortInteractor.currentSort, ids: ids)
        } else {
            categoryData = sectionInteractor.listAll(sort: sortInteractor.currentSort)
        }
    }
    
    func reloadTokens() {
        let allServices = categoryData.allServices
        let totp = allServices.filter { $0.tokenType == .totp || $0.tokenType == .steam }
        let hotp = allServices.filter { $0.tokenType == .hotp }
        tokenInteractor.start(timedSecrets: totp.map {
            TimedSecret(
                secret: $0.secret,
                period: $0.tokenPeriod ?? .defaultValue,
                digits: $0.tokenLength,
                algorithm: $0.algorithm,
                tokenType: $0.tokenType
            )
        }, counterSecrets: hotp.map {
            CounterSecret(
                secret: $0.secret,
                counter: $0.counter ?? TokenType.hotpDefaultValue,
                digits: $0.tokenLength,
                algorithm: $0.algorithm
            )
        })
    }
    
    func createSnapshot(
        state: TokensModuleInteractorState,
        isSearching: Bool
    ) -> NSDiffableDataSourceSnapshot<TokensSection, TokenCell> {
        let snapshot: NSDiffableDataSourceSnapshot<TokensSection, TokenCell>
        switch state {
        case .normal: snapshot = createNormalSnapshot(isSearching: isSearching)
        case .edit: snapshot = createEditSnapshot(isSearching: isSearching)
        }
        
        return snapshot
    }
    
    // MARK: - News
    var hasUnreadNews: Bool {
        newsInteractor.hasUnreadNews || hasUnreadLocalNotification
    }
    
    func fetchNews(completion: @escaping () -> Void) {
        newsInteractor.fetchList { [weak self] in
            self?.checkLocalNotifications(completion: completion)
        }
    }
    
    private func checkLocalNotifications(completion: @escaping () -> Void) {
        localNotificationFetchInteractor.getNotification { [weak self] notification in
            guard let notification else {
                self?.hasUnreadLocalNotification = false
                completion()
                return
            }
            self?.hasUnreadLocalNotification = !notification.wasRead
            completion()
        }
    }
    
    // MARK: Pass promo cell
    func markPassPromoCellAsSeen() {
        appInfoInteractor.markPassPromoAsSeen()
    }
    
    func markPassPromoCellAsNavigated() {
        appInfoInteractor.markPassPromoDateNavigatedToAppStore()
    }

    var allServicesRemovedPending: Bool {
        cloudBackupInteractor.allServicesRemovedPending
    }

    func clearAllServicesRemovedPending() {
        cloudBackupInteractor.clearAllServicesRemovedPending()
    }

    var openAddServiceOnAppear: Bool {
        appStateInteractor.openAddServiceOnAppear
    }

    func setOpenAddServiceOnAppear(_ value: Bool) {
        appStateInteractor.setOpenAddServiceOnAppear(value)
    }

    var focusSearchOnAppear: Bool {
        appStateInteractor.focusSearchOnAppear
    }

    func setFocusSearchOnAppear(_ value: Bool) {
        appStateInteractor.setFocusSearchOnAppear(value)
    }

    private var showPassPromoCell: Bool {
        guard !appInfoInteractor.wasPassPromoSeen else { return false }
        if appInfoInteractor.is2FASPASSInstalled {
            return false
        }
        let markDate = appInfoInteractor.passPromoDateNavigatedToAppStore
        let firstRunDate = appInfoInteractor.dateOfFirstRun
        let date: Date = {
            if let markDate {
                return markDate
            }
            return firstRunDate
        }()
        return date.days(from: .now) >= daysTillPassCellPresentation
    }
}

private extension TokensModuleInteractor {
    /// Only in the first session after the introduction, which turns the backup on – unless it's blocked by MDM
    var isSyncStatusVisible: Bool {
        rootInteractor.isFirstSessionAfterIntroduction && !mdmInteractor.isBackupBlocked
    }
    
    /// After the first successful sync the status is hidden for good – later syncs (e.g. after coming back
    /// from the background) don't bring it back
    func handleSyncStateChange() {
        if cloudBackupInteractor.iCloudState == .enabled(sync: .synced) {
            hasSyncSucceeded = true
        }
        syncStatusChanged?()
    }
    
    private func setupLinkInteractor() {
        linkInteractor.showCodeAlreadyExists = { [weak self] in self?.linkAction?(.codeAlreadyExists) }
        linkInteractor.showIncorrectCode = { [weak self] in self?.linkAction?(.incorrectCode) }
        linkInteractor.showShouldAddCode = { [weak self] in self?.linkAction?(.shouldAddCode(descriptionText: $0)) }
        linkInteractor.reloadDataAndRefresh = { [weak self] in self?.linkAction?(.newData) }
        linkInteractor.shouldRename = { [weak self] currentName, secret in
            self?.linkAction?(.shouldRename(currentName: currentName, secret: secret))
        }
        linkInteractor.serviceWasCreated = { [weak self] in self?.linkAction?(.serviceWasCreaded(serviceData: $0)) }
        #if DEBUG
        linkInteractor.showTwoFASWebExtensionPairing = { [weak self] extensionID, wasUserAskedAboutPush in
            self?.linkAction?(
                .twoFASWebExtensionPairing(extensionID: extensionID, wasUserAskedAboutPush: wasUserAskedAboutPush)
            )
        }
        #endif
    }
    
    private func createNormalSnapshot(isSearching: Bool) -> NSDiffableDataSourceSnapshot<TokensSection, TokenCell> {
        var snapshot = NSDiffableDataSourceSnapshot<TokensSection, TokenCell>()
        var sections: [TokensSection] = []
        
        let showPassCell = showPassPromoCell
        let passSection = TokensSection(
            title: nil,
            sectionID: UUID(),
            sectionData: nil,
            isCollapsed: false,
            elementCount: 1,
            isSearching: false,
            position: .first
        )
        if showPassCell {
            sections.append(passSection)
        }
        
        var startIndex: Int = 0
        var currentIndex: Int = 0
        let totalIndex: Int = categoryData.count - 1
        
        if categoryData.contains(where: { $0.section == nil }) {
            startIndex = 1
        }
        
        let sectionZeroTitle = sectionInteractor.sectionZeroTitle
        let data = categoryData.reduce([TokensSection: [TokenCell]]()) { dict, category -> [
            TokensSection: [TokenCell]
        ] in
            var dict = dict
            let gridCells = category.services
            let isCollapsed: Bool = {
                category.section?.isCollapsed ?? (
                    sectionInteractor.isSectionZeroCollapsed && !isMainOnlyCategory
                )
            }()
            let gridSection = TokensSection(
                title: category.section?.title ?? sectionZeroTitle,
                sectionID: category.section?.sectionID,
                sectionData: category.section,
                isCollapsed: isCollapsed,
                elementCount: gridCells.count,
                isSearching: isSearching,
                position: sectionPosition(for: startIndex, currentIndex: currentIndex, totalIndex: totalIndex)
            )
            currentIndex += 1
            
            if (isSearching && !gridCells.isEmpty) || !isSearching {
                sections.append(gridSection)
                
                if !gridSection.isCollapsed || isSearching {
                    dict[gridSection] = gridCells.map { createCell(with: $0) }
                }
            }
            return dict
        }
        snapshot.appendSections(sections)
        data.forEach { key, value in
            snapshot.appendItems(value, toSection: key)
        }
        
        if showPassCell {
            snapshot
                .appendItems(
                    [
                        .init(
                            name: "",
                            secret: "",
                            cellType: .pass,
                            serviceTypeName: "",
                            additionalInfo: nil,
                            logoType: .label("", .brown),
                            category: .brown,
                            serviceData: nil,
                            canBeDragged: false,
                            useNextToken: false
                        )
                    ],
                    toSection: passSection
                )
        }
        
        return snapshot
    }
    
    private func createEditSnapshot(isSearching: Bool) -> NSDiffableDataSourceSnapshot<TokensSection, TokenCell> {
        var snapshot = NSDiffableDataSourceSnapshot<TokensSection, TokenCell>()
        
        var startIndex: Int = 0
        var currentIndex: Int = 0
        let totalIndex: Int = categoryData.count - 1
        let sectionZeroTitle = sectionInteractor.sectionZeroTitle
        
        if !categoryData.contains(where: { $0.section == nil }) {
            let emptySection = TokensSection(
                title: sectionZeroTitle,
                sectionID: nil,
                sectionData: nil,
                isCollapsed: false,
                elementCount: 0,
                isSearching: isSearching,
                position: .notUsed
            )
            snapshot.appendSections([emptySection])
            snapshot.appendItems([createEmptyCell()], toSection: emptySection)
        } else {
            startIndex = 1
        }
        var sections: [TokensSection] = []
        let data = categoryData.reduce([TokensSection: [TokenCell]]()) { dict, category -> [
            TokensSection: [TokenCell]
        ] in
            var dict = dict
            let gridCells = category.services
            let gridSection = TokensSection(
                title: category.section?.title ?? sectionZeroTitle,
                sectionID: category.section?.sectionID,
                sectionData: category.section,
                isCollapsed: false,
                elementCount: gridCells.count,
                isSearching: isSearching,
                position: sectionPosition(for: startIndex, currentIndex: currentIndex, totalIndex: totalIndex)
            )
            currentIndex += 1
            
            if (isSearching && !gridCells.isEmpty) || !isSearching {
                sections.append(gridSection)
                
                if category.services.isEmpty {
                    dict[gridSection] = [createEmptyCell()]
                } else {
                    dict[gridSection] = gridCells.map { createCell(with: $0) }
                }
            }
            return dict
        }
        snapshot.appendSections(sections)
        data.forEach { key, value in
            snapshot.appendItems(value, toSection: key)
        }
        return snapshot
    }
    
    private func createCell(with serviceData: ServiceData) -> TokenCell {
        let cellType: TokenCell.CellType = {
            switch serviceData.tokenType {
            case .totp: return .serviceTOTP
            case .steam: return .serviceSteam
            case .hotp: return .serviceHOTP
            }
        }()
        return .init(
            name: serviceData.name,
            secret: serviceData.secret,
            cellType: cellType,
            serviceTypeName: serviceDefinitionsInteractor.serviceName(for: serviceData.serviceTypeID) ?? "",
            additionalInfo: serviceData.additionalInfo,
            logoType: serviceData.iconTypeParsed,
            category: serviceData.categoryColor,
            serviceData: serviceData,
            canBeDragged: canBeDragged,
            useNextToken: appearanceInteractor.isNextTokenEnabled
        )
    }
    
    private func createEmptyCell() -> TokenCell {
        .init(
            name: "",
            secret: UUID().uuidString,
            cellType: .placeholder,
            serviceTypeName: "",
            additionalInfo: nil,
            logoType: .image(UIImage()),
            category: TintColor.green,
            serviceData: nil,
            canBeDragged: canBeDragged,
            useNextToken: appearanceInteractor.isNextTokenEnabled
        )
    }
    
    private func sectionPosition(for startIndex: Int, currentIndex: Int, totalIndex: Int) -> TokensSection.Position {
        if startIndex > currentIndex || totalIndex < 1 {
            return .notUsed
        }
        if startIndex == currentIndex {
            return .first
        } else if currentIndex == totalIndex {
            return .last
        }
        
        return .middle
    }
    
    private func tokenTypeForService(_ serviceData: ServiceData) -> TokenTimeType? {
        let secret = serviceData.secret
        
        if serviceData.tokenType == .totp || serviceData.tokenType == .steam {
            guard let token = tokenInteractor.TOTPToken(for: secret) else { return nil }
            if appearanceInteractor.isNextTokenEnabled && token.willChangeSoon {
                return .next(token.next)
            }
            return .current(token.current)
        }
        guard let token = tokenInteractor.HOTPToken(for: secret) else { return nil }
        return .current(token)
    }
    
    private func copyToken(_ token: String) {
        notificationsInteractor.copy(value: token.removeWhitespaces())
    }
    
    private func copyNextToken(_ token: String) {
        notificationsInteractor.copy(value: token.removeWhitespaces())
    }
}

private extension ServiceData {
    var categoryColor: TintColor { self.badgeColor ?? .default }
    
    var iconTypeParsed: LogoType {
        switch iconType {
        case .brand:
            return .image(ServiceIcon.for(iconTypeID: iconTypeID))
        case .label:
            return .label(labelTitle, labelColor)
        }
    }
}
