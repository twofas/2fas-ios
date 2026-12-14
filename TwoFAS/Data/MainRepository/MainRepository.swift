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
import Storage
import Common
import NetworkStack
import PushNotifications

protocol MainRepository: AppLockStateStoring, AutoFillStoring, TrashingServiceStoring {
    // MARK: - Security
    var isPINSet: Bool { get }
    var currentCodeLength: Int { get }
    func isPINCorrect(_ code: [Int]) -> Bool
    var biometryType: BiometryType { get }
    var isBiometryEnabled: Bool { get }
    var isBiometryAvailable: Bool { get }
    func enableBiometry()
    func disableBiometry()
    func clearAllUserDefaults()
        
    var pinType: PINType? { get }
    func setPINOff()
    func validatePIN(_ PIN: String) -> Bool
    func savePIN(_ PIN: String, typeOfPIN: PINType)
    
    func securityApplicationWillEnterForeground()
    func securityApplicationDidBecomeActive()
    func securityLockApplication()
    var securityIsAuthenticationRequired: Bool { get }
    
    // MARK: App lock
    var appLockAttempts: AppLockAttempts? { get }
    func setAppLockAttempts(_ value: AppLockAttempts)

    var appLockBlockTime: AppLockBlockTime? { get }
    func setAppLockBlockTime(_ value: AppLockBlockTime)
  
    var lockAppUntil: Date? { get }
    func setLockAppUntil(date: Date)
    func clearLockAppUntil()
    
    var failedPINAttempts: Int { get }
    func setFailedPINAttempts(_ value: Int)
    
    // MARK: - Extensions
    var areWidgetsEnabled: Bool { get }
    var shouldShowWidgetEnablingWarning: Bool { get }
    func enableWidgets()
    func disableWidgets()
    func markWidgetEnablingWarningAsShown()
    func reloadWidgets()
    // MARK: Exchange Token
    var exchangeToken: String? { get }
    func setExchangeToken(_ key: String)
    func clearExchangeToken()
    
    // MARK: - Appearance
    
    // MARK: Next Token
    var isNextTokenEnabled: Bool { get }
    func enableNextToken()
    func disableNextToken()
    // MARK: Active Search
    var isActiveSearchEnabled: Bool { get }
    func enableActiveSearch()
    func disableActiveSearch()
    // MARK: List style
    var selectedListStyle: ListStyle { get }
    func setSelectListStyle(_ listStyle: ListStyle)
    // MARK: Hide tokens
    var areTokensHidden: Bool { get }
    func setTokensHidden(_ hidden: Bool)
    // MARK: Animation
    var shouldAnimate: Bool { get }
    // MARK: Main menu
    var isMainMenuPortraitCollapsed: Bool { get }
    func setIsMainMenuPortraitCollapsed(_ isCollapsed: Bool)
    var isMainMenuLandscapeCollapsed: Bool { get }
    func setIsMainMenuLandscapeCollapsed(_ isCollapsed: Bool)
    
    // MARK: - Tokens
    func token(
        secret: Secret,
        time: Date?,
        digits: Digits,
        period: Period,
        algorithm: Common.Algorithm,
        counter: Int,
        tokenType: TokenType
    ) -> TokenValue
    
    // MARK: - General
    var currentAppVersion: String { get }
    func setIntroductionAsShown()
    func introductionWasShown() -> Bool
    /// `true` from the moment the introduction is finished until the app is terminated
    var isFirstSessionAfterIntroduction: Bool { get }
    func setCrashlyticsDisabled(_ disabled: Bool)
    var isCrashlyticsDisabled: Bool { get }
    
    func initialPermissionStateSetChildren(_ children: [PermissionsStateChildDataControllerProtocol])
    func initialPermissionStateInitialize()
    
    var is2FASPASSInstalled: Bool { get }
    var dateOfNoCompanionApp: Date? { get }
    func saveDateOfNoCompanionApp(_ date: Date)
    func clearDateOfNoCompanionApp()
    
    var notificationGroupID: String? { get }
    func createNotificationGroupID()
    
    var appState: AppState { get }
    func saveAppState(_ appState: AppState)
    
    var willURLBeHandled: Bool { get }
    func clearURLWillBeHandled()
    func markURLWillBeHandled()

    func copy(_ str: String)

    // MARK: - Quick Action
    func storeQuickAction(_ action: QuickAction)
    func takeQuickAction() -> QuickAction?
    var openBackupExportOnAppear: Bool { get }
    func setOpenBackupExportOnAppear(_ value: Bool)
    var openAddServiceOnAppear: Bool { get }
    func setOpenAddServiceOnAppear(_ value: Bool)
    var focusSearchOnAppear: Bool { get }
    func setFocusSearchOnAppear(_ value: Bool)

    // MARK: - Services
    var hasServices: Bool { get }
    
    // MARK: - Cloud
    var secretSyncError: ((String) -> Void)? { get set }
    var isCloudBackupConnected: Bool { get }
    var isCloudBackupSynced: Bool { get }
    var isCloudBackupSyncing: Bool { get }
    var successSyncDate: Date? { get }
    var cloudCurrentState: CloudState { get }
    /// The error that ended the backup, kept until the next sync starts or the user dismisses it
    var cloudSyncError: CloudState.NotAvailableReason? { get }
    func clearCloudSyncError()
    func registerForCloudStateChanges(_ listener: @escaping CloudStateListener, id: CloudStateListenerID)
    func unregisterForCloudStageChanges(with id: CloudStateListenerID)
    func enableCloudBackup()
    func disableCloudBackup()
    func synchronizeBackup()
    func syncDidReceiveRemoteNotification(
        userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    )
    func erase(completion: @escaping ResultCallback)
    func syncDebugReloadAllKeys()
    func saveSuccessSyncDate(_ date: Date?)
    var allServicesRemovedPending: Bool { get }
    func markAllServicesRemovedAsPending()
    func clearAllServicesRemovedPending()
    // MARK: Watch Pair
    func watchPairingList() -> [PairedWatch]
    func watchPairingUnpair(_ pairedWatch: PairedWatch)
    func watchPairingRename(_ pairedWatch: PairedWatch, newName: String)
    func watchPairingPair(deviceCodePath: DeviceCodePath, deviceName: String)
    // MARK: Migration
    var cloudShowMigrationToNewestVersion: (() -> Void)? { get set }
    var cloudMigrationEndedSuccessfuly: (() -> Void)? { get set }
    var cloudReencryptionEndedSuccessfuly: (() -> Void)? { get set }
    var cloudShowiCloudIsEncryptedByUser: (() -> Void)? { get set }
    var cloudShowiCloudIsEncryptedBySystem: (() -> Void)? { get set }
    var cloudShowNeverVersionOfiCloud: (() -> Void)? { get set }
    var cloudShowMissingSystemKey: (() -> Void)? { get set }
    var cloudCurrentEncryption: CloudEncryptionType? { get }
    var cloudBackupEncryption: CloudEncryptionType? { get }
    func cloudChangePassword(_ password: String)
    func cloudSetMissingUserPassword(_ password: String)
    func cloudRecoverMissingUserKey(_ password: String, completion: @escaping (Bool) -> Void)
    func cloudMigrateToSystemPassword() -> Bool
    func cloudSwitchLocallyToUseSystemPassword()
    func cloudVerifyUserPassword(_ password: String, completion: @escaping (Bool) -> Void)
    // MARK: Encryption
    func cloudExportKeys() -> (salt: Data, systemKey: Data)?
    func cloudImportKeys(salt: Data, systemKey: Data) -> CloudKeysImportResult
    func cloudPackKeys(salt: Data, systemKey: Data) -> Data?
    func cloudUnpackKeys(from jsonData: Data) -> (salt: Data, systemKey: Data)?
    func cloudReloadKeys()
    func cloudDebugDisableAndForgetAll()
    func cloudCreateEncryptionElements()
    var cloudUsesLocalSystemKey: Bool { get }
    var cloudHasSharedSystemKey: Bool { get }
    func cloudAdoptDeliveredSystemKey()
    func cloudPromoteLocalSystemKey() -> Bool

    // MARK: - Import
    var fileURL: URL? { get set }
    func countNewServices(from services: [ServiceData]) -> Int
    func importServices(_ services: [ServiceData], sections: [CommonSectionData]) -> Int
    func openFile(url: URL, completion: @escaping (Result<Data, OpenError>) -> Void)
    
    // MARK: - Export
    func export(with password: String?, finished: @escaping (URL?) -> Void)
    
    // MARK: - Storage
    var storageError: ((String) -> Void)? { get set }
    
    func saveStorage()
    func trashService(_ serviceData: ServiceData)
    func untrashService(_ serviceData: ServiceData)
    func listTrashedServices() -> [ServiceData]
    func listAllExistingServices() -> [ServiceData]
    func listAllNotTrashed() -> [ServiceData]
    func serviceExists(for secret: String) -> ServiceExistenceStatus
    func trashedService(for secret: String) -> ServiceData?
    func addService(
        name: String,
        secret: String,
        serviceTypeID: ServiceTypeID?,
        additionalInfo: String?,
        rawIssuer: String?,
        otpAuth: String?,
        tokenPeriod: Period?,
        tokenLength: Digits,
        badgeColor: TintColor?,
        iconType: IconType,
        iconTypeID: IconTypeID,
        labelColor: TintColor,
        labelTitle: String,
        algorithm: Algorithm,
        counter: Int?,
        tokenType: TokenType,
        source: ServiceSource
    )
    func addService(
        name: String,
        secret: String,
        serviceTypeID: ServiceTypeID?,
        additionalInfo: String?,
        rawIssuer: String?,
        otpAuth: String?,
        tokenPeriod: Period?,
        tokenLength: Digits,
        badgeColor: TintColor?,
        iconType: IconType,
        iconTypeID: IconTypeID,
        labelColor: TintColor,
        labelTitle: String,
        algorithm: Algorithm,
        counter: Int?,
        tokenType: TokenType,
        source: ServiceSource,
        sectionID: SectionID?
    )
    #if DEV
    /// Adds a service without triggering a cloud sync. Used by debug bulk generation
    /// to avoid firing one availability check + cache purge per inserted service.
    func addServiceWithoutSync(
        name: String,
        secret: String,
        serviceTypeID: ServiceTypeID?,
        additionalInfo: String?,
        rawIssuer: String?,
        otpAuth: String?,
        tokenPeriod: Period?,
        tokenLength: Digits,
        badgeColor: TintColor?,
        iconType: IconType,
        iconTypeID: IconTypeID,
        labelColor: TintColor,
        labelTitle: String,
        algorithm: Algorithm,
        counter: Int?,
        tokenType: TokenType,
        source: ServiceSource,
        sectionID: SectionID?
    )
    /// Counts of the records of deleted services and sections (tombstones)
    var deletionsCount: (services: Int, sections: Int) { get }
    func removeAllDeletions()
    #endif
    func updateService(
        _ serviceData: ServiceData,
        name: String,
        serviceTypeID: ServiceTypeID?,
        additionalInfo: String?,
        badgeColor: TintColor?,
        iconType: IconType,
        iconTypeID: IconTypeID,
        labelColor: TintColor,
        labelTitle: String,
        counter: Int?
    )
    func deleteService(_ serviceData: ServiceData)
    func service(for secret: String) -> ServiceData?
    func incrementCounter(for: Secret)
    func listAllServicesWithingCategories(
        for phrase: String?,
        sorting: SortType,
        ids: [ServiceTypeID]
    ) -> [CategoryData]
    func countServices() -> Int
    func obtainNextUnknownCodeCounter() -> Int
    func moveSectionDown(_ sectionData: SectionData)
    func moveSectionUp(_ sectionData: SectionData)
    func deleteSection(_ sectionData: SectionData)
    func renameSection(_ sectionData: SectionData, newTitle: String)
    func moveService(_ service: ServiceData, from oldIndex: Int, to newIndex: Int, newSection: SectionData?)
    func setSectionZeroIsCollapsed(_ isCollapsed: Bool)
    func collapseSection(_ sectionData: SectionData, isCollapsed: Bool)
    var isSectionZeroCollapsed: Bool { get }
    /// The name the user gave to the default group, `nil` – the default one
    var sectionZeroTitle: String? { get }
    func setSectionZeroTitle(_ title: String?)
    
    // MARK: - App info
    var appVersion: String? { get }
    var appBundleIdentifier: String? { get }
    var dateOfFirstRun: Date? { get }
    func saveDateOfFirstRun(_ date: Date)
    var wasPassPromoSeen: Bool { get }
    func markPassPromoAsSeen()
    var passPromoDateNavigatedToAppStore: Date? { get }
    func markPassPromoDateNavigatedToAppStore()
    
    // MARK: - Lock Screen
    var isLockScreenActive: Bool { get }
    func lockScreenActive()
    func lockScreenInactive()

    // MARK: - Biometry authentication (in-app)
    var isBiometryAuthenticating: Bool { get }
    func biometryAuthenticationStarted()
    func biometryAuthenticationEnded()
    
    // MARK: - Code
    var storedURL: URL? { get }
    func handleURL(_ url: URL) -> (canHandle: Bool, shouldSave: Bool)
    func storeURL(_ code: URL)
    func hasStoredURL() -> Bool
    func clearStoredURL()
    func codeFromStoredURL() -> Code?
    func codeTypeFromStoredURL() -> CodeType?
    var hasIncorrectCode: Bool { get }
    func clearHasIncorrectCode()
    func saveHasIncorrectCode()
    
    // MARK: - Old controllers
    var security: SecurityProtocol { get }
    var timerHandler: TimerHandler { get }
    var counterHandler: CounterHandler { get }
    var notificationStateController: NotificationStateProtocol { get }
    var channelStateController: FCMHandlerProtocol { get }
    
    // MARK: - Vision
    func scan(image: UIImage, completion: @escaping (Result<[String], ScanImageError>) -> Void)
    
    // MARK: - Sort
    var sortType: SortType? { get }
    func setSortType(_ sortType: SortType)
    
    // MARK: - RSA Encryption
    var privateRSAKey: Data? { get }
    var publicRSAKey: Data? { get }
    var areRSAExtensionKeysGenerated: Bool { get }
    
    func generateRSAPair() -> (privateKey: Data, publicKey: Data)?
    func decryptRSA(data dataToDecryptInBase64String: String, using privateKey: Data) -> Data?
    func encryptRSA(data: Data, using publicKeyInBase64String: String) -> Data?
    func saveRSAKeys(privateKey: Data, publicKey: Data)
    func markRSAExtensionKeysAsGenerated()
    func clearRSAExtensionKeys()
    
    // MARK: - Device name
    var getProposedDeviceName: String { get }
    var savedDeviceName: String? { get }
    func saveNewDeviceName(_ newDeviceName: String)
    
    // MARK: - DeviceID
    var isDeviceIDSet: Bool { get }
    var deviceID: String? { get }
    func saveDeviceID(_ deviceID: String)
    func clearDeviceID()
    var registrationDate: Date? { get }
    func saveRegistrationDate()
    
    // MARK: - Request signing
    var publicSigningKey: String? { get }
    var isPublicSigningKeyUploaded: Bool { get }
    var isSigningKeyLost: Bool { get }
    func markPublicSigningKeyAsUploaded()
    
    // MARK: - FCM Token
    var isGCMTokenSet: Bool { get }
    var gcmToken: String? { get }
    func saveGCMToken(_ gcmToken: String)
    func clearGCMToken()
    
    // MARK: - Network
    var hasSSLNetworkError: Bool { get }
    func markSSLNetworkError()
    func clearSSLNetworkError()
    
    func registerDevice(
        for name: String,
        gcmToken: GCMToken?,
        publicSigningKey: String?,
        completion: @escaping (Result<RegisterDevice.ResultData, NetworkError>) -> Void
    )
    func pairWithWebExtension(
        for deviceID: DeviceID,
        extensionID: ExtensionID,
        deviceName: String,
        devicePublicKey: String,
        completion: @escaping (Result<PairWithWebExtension.ResultData, NetworkError>) -> Void
    )
    func listAllPairings(
        for deviceID: DeviceID,
        completion: @escaping (Result<ListAllPairings.ResultData, NetworkError>) -> Void
    )
    func getPairing(
        for deviceID: DeviceID,
        extensionID: ExtensionID,
        completion: @escaping (Result<GetPairing.ResultData, NetworkError>) -> Void
    )
    func deletePairing(
        for deviceID: DeviceID,
        extensionID: ExtensionID,
        completion: @escaping (Result<Void, NetworkError>) -> Void
    )
    func deleteAllPairings(
        for deviceID: DeviceID,
        completion: @escaping (Result<Void, NetworkError>) -> Void
    )
    func updateDeviceNameToken(
        _ deviceName: String,
        gcmToken: String,
        publicSigningKey: String?,
        for deviceID: String,
        completion: @escaping (Result<Void, NetworkError>) -> Void
    )
    func listAll2FARequests(
        for deviceID: DeviceID,
        completion: @escaping (Result<ListAll2FARequests.ResultData, NetworkError>) -> Void
    )
    func send2FAToken(
        for deviceID: DeviceID,
        extensionID: ExtensionID,
        tokenRequestID: String,
        token: String,
        completion: @escaping (Result<Void, NetworkError>) -> Void
    )
    func listAllNews(
        publishedAfter: String,
        lang: String,
        group: String,
        noCompanionAppFrom: String?,
        completion: @escaping (Result<[ListNews.NewsEntry], NetworkError>) -> Void
    )
    // MARK: - Notifications state
    var notificationState: PushNotificationState { get }
    func setNotificationState(_ state: PushNotificationState)
    
    // MARK: - Pairing web extension
    func savePairedExtension(with extensionID: ExtensionID, name: String, publicKey: String)
    func listAllPairedExtensions() -> [PairedWebExtension]
    func deletePairedExtension(with extensionID: ExtensionID)
    func updateName(for extensionID: ExtensionID, newName: String)
    
    // MARK: - Auth Request for web extension
    func removeAuthRequest(for extensionID: ExtensionID)
    func removeAuthRequest(_ authRequest: PairedAuthRequest)
    func removeAuthRequests(_ authRequests: [PairedAuthRequest])
    func createAuthRequest(for secret: String, extensionID: ExtensionID, domain: String)
    func listAllAuthRequests(for secret: String) -> [PairedAuthRequest]
    func listAllAuthRequests(for domain: String, extensionID: ExtensionID) -> [PairedAuthRequest]
    func updateAuthRequestUsage(for authRequest: PairedAuthRequest)
    func removeAllAuthRequests()
    func addIgnoredTokenRequestIDs(_ id: String)
    func ignoredTokenRequestIDs() -> [String]
    
    // MARK: Time Offset
    var currentDate: Date { get }
    
    // MARK: - News
    func setIsFetchingNews(_ isFetching: Bool)
    func isFetchingNews() -> Bool
    func saveLastNewsFetch(_ lastFetch: Date)
    func lastNewsFetch() -> Date?
    func createNewsEntry(from newsEntry: ListNewsEntry)
    func deleteNewsEntry(with newsEntry: ListNewsEntry)
    func updateNewsEntry(with newsEntry: ListNewsEntry)
    func markNewsEntryAsRead(with newsEntry: ListNewsEntry)
    func listAllNews() -> [ListNewsEntry]
    func listAllFreshlyAddedNews() -> [ListNewsEntry]
    func hasNewsEntriesUnreadItems() -> Bool
    func markAllNewsEntriesAsRead()
    func storeNewsCompletions(_ completion: @escaping () -> Void)
    func callAndClearNewsCompletions()
        
    // MARK: - Push Notifications
    func lastSavedNotification() -> LastSavedNotification?
    func clearLastSavedNotification()
    func didRegisterForRemoteNotifications(withDeviceToken deviceToken: Data)
    func didFailToRegisterForRemoteNotifications(with error: Error)
    
    // MARK: - Categories/Sections
    func listAllSections() -> [SectionData]
    func moveServiceToSection(secret: String, sectionID: SectionID?)
    func section(for secret: String) -> SectionData?
    @discardableResult
    func createSection(with title: String) -> SectionID
    
    // MARK: - Service Definition
    func serviceDefinition(using serviceTypeID: ServiceTypeID) -> ServiceDefinition?
    func serviceName(for serviceTypeID: ServiceTypeID?) -> String?
    func allServiceDefinitions() -> [ServiceDefinition]
    func findService(using issuer: String) -> ServiceDefinition?
    func findLegacyService(using string: String) -> ServiceTypeID?
    func findLegacyIcon(using string: String) -> IconTypeID?
    func findServices(byTag searchText: String) -> [ServiceDefinition]
    func findServicesByTagOrIssuer(_ searchText: String, exactMatch: Bool, useTags: Bool) -> [ServiceDefinition]
    func findServices(domain searchText: String) -> [ServiceDefinition]
    
    // MARK: - Icons
    func iconTypeID(for serviceTypeID: ServiceTypeID?) -> UIImage
    func grouppedList() -> [IconDescriptionGroup]
    func iconName(for iconTypeID: IconTypeID) -> String?

    // MARK: - Camera
    var permission: CameraPermissionState { get }
    var isCameraPresent: Bool { get }
    func checkForPermission() -> CameraPermissionState
    func requestPermission(result: @escaping (CameraPermissionState) -> Void)
    
    // MARK: - Logs
    func generateLogs() -> String
    var totalDiskSpace: String { get }
    var freeDiskSpace: String { get }
    var usedDiskSpace: String { get }
    var currentDevice: String { get }
    var systemVersion: String { get }

    // MARK: - Guides
    func listAllGuides() -> [ServiceGuide]
    func loadGuideData(for serviceGuide: ServiceGuide) -> ServiceGuideDescription?
    
    // MARK: - Data injections
    var serviceNameTranslation: String { get }
    
    // MARK: - Time Verification
    func timeVerificationStart()
    
    // MARK: - MDM options
    var mdmIsBackupBlocked: Bool { get }
    var mdmIsBiometryBlocked: Bool { get }
    var mdmIsBrowserExtensionBlocked: Bool { get }
    var mdmIsAutoFillBlocked: Bool { get }
    var mdmLockoutAttempts: AppLockAttempts? { get }
    var mdmLockoutBlockTime: AppLockBlockTime? { get }
    var mdmIsPasscodeRequried: Bool { get }
    
    // MARK: - Local Notifications
    var localNotificationPublicationDate: Date? { get }
    func saveLocalNotificationPublicationDate(_ date: Date?)
    
    var localNotificationPublicationID: String? { get }
    func saveLocalNotificationPublicationID(_ ID: String?)
    
    var localNotificationWasRead: Bool { get }
    func saveLocalNotificationWasRead(_ wasRead: Bool)
    
    var localNotificationCycle: Int { get }
    func saveLocalNotificationCycle(_ cycle: Int)
    
    var runCount: Int { get }
    func saveRunCount(_ count: Int)
    
    var localNotificationsHandled: Bool { get }
    func markLocalNotificationsAsHandled()

    // MARK: - AutoFill
    /// The other AutoFill requirements come from `AutoFillStoring`
    var autoFillInbox: AutoFillInbox { get }
}
