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
import Protection
import PushNotifications
import Common
import Sync
import NetworkStack
import TimeVerification
import Content

final class MainRepositoryImpl: MainRepository {
    let service: ServiceHandler
    let pushNotifications: PushNotifications
    let cameraPermissions: CameraPermissions
    let security: SecurityProtocol
    let protectionModule: Protection
    let storage: Storage
    let timerHandler: TimerHandler
    let counterHandler: CounterHandler
    let timeVerificationController: TimeVerificationController
    let categoryHandler: CategoryHandler
    let sectionHandler: SectionHandler
    let cloudHandler: CloudHandlerType
    let extensionsStorage: ExtensionsStorage
    let userDefaultsRepository: UserDefaultsRepository
    let storageRepository: StorageRepository
    let logDataChange: LogDataChange
    let networkStack = NetworkStack(
        baseURL: Config.API.baseURL,
        notificationsBaseURL: Config.API.notificationsURL,
        signPayload: { RequestSigningKey.signature(for: $0) },
        currentDate: { TimeOffsetStorage.currentDate }
    )
    let iconDatabase: IconDescriptionDatabase = IconDescriptionDatabaseImpl()
    let serviceDefinitionDatabase: ServiceDefinitionDatabase = ServiceDefinitionDatabaseImpl()
    let iconDescriptionDatabase: IconDescriptionDatabase = IconDescriptionDatabaseImpl()
    let initialPermissionStateDataController = PermissionsStateDataController()
    let mdmRepository: MDMRepository = MDMRepositoryImpl()
    let syncMigration: SyncMigrationHandling
    let syncErrorRecorder: SyncErrorRecorder
    let watchPairing: WatchPairHandling
    
    let serviceNameTranslation: String
    let notificationCenter = NotificationCenter.default
    
    private static var _shared: MainRepositoryImpl!
    
    lazy var notificationStateController: NotificationStateProtocol = { pushNotifications.notificationState }()
    lazy var channelStateController: FCMHandlerProtocol = { pushNotifications.fcmHandler }()
        
    var currentDate: Date {
        timeVerificationController.currentDate
    }
    
    var ignoredTokenRequestIDsList: [String] = []
    
    static var shared: MainRepository {
        if _shared == nil {
            // Every entry point of the app checks the preflight first – nothing may use the data before it's ready
            guard LocalStoragePreflight.run(userVisible: false) == .ready else {
                fatalError("MainRepository used while the local storage isn't ready")
            }
            MainRepositoryImpl.create(
                serviceNameTranslation: DataExternalTranslations.serviceNameTranslation
            )
        }
        return _shared
    }
    
    var storedURL: URL?
    var hasIncorrectCode: Bool
    var fileURL: URL?
    var sslNetworkError = false
    var lastFetchedNewsTimestamp: Date?
    var isFetchingNewsFlag = false
    var newsCompletions: [() -> Void] = []
    var storageError: ((String) -> Void)?
    
    var _isLockScreenActive = false
    var _isBiometryAuthenticating = false
    var _areLocalNotificationsHandled = false
    var _urlWillBeHandled = false

    var _appState: AppState = .unknown

    var _pendingQuickAction: QuickAction?
    var _openBackupExportOnAppear = false
    var _openAddServiceOnAppear = false
    var _focusSearchOnAppear = false
    var _isFirstSessionAfterIntroduction = false
    
    // Cached values for higher pefrormance
    var cachedSortType: SortType?
    var cachedSortTypeInitialized = false
    var cachedSectionZeroTitle: String?
    var cachedSectionZeroTitleInitialized = false
    var _notificationState: PushNotificationState = .unknown
    
    /// The local storage has to be ready (`LocalStoragePreflight`): the stores are migrated and the key can be used
    static func create(serviceNameTranslation: String) {
        ServiceIcon.log = { AppEventLog(.missingIcon($0)) }
        let protection = LocalStoragePreflight.protection
        
        EncryptionHolder.initialize(with: protection.localKeyEncryption)
        
        let storage = Storage(
            readOnly: false,
            cipher: protection.localStorageCipher,
            allowsMigration: true
        ) { error in
            DebugLog(error)
        }
        storage.loadStore()
        storage.removeExpiredDeletions()

        LogStorage.setStorage(storage.log)
        
        let serviceMigration = ServiceMigrationController(storageRepository: storage.storageRepository)
        
        SyncInstance.initialize(
            commonSectionHandler: storage.section,
            commonServiceHandler: storage.service,
            reference: protection.reference,
            localEncryptionKeyData: protection.localEncryptionKeyData,
            cipher: protection.localStorageCipher,
            allowsMigration: true,
            storageMigrationDeferred: false
        ) {
            DebugLog("Sync: \($0)")
        }
        SyncInstance.migrateStoreIfNeeded()
        serviceMigration.migrateIfNeeded()
        
        let security = Security(biometric: protection.biometricAuth, codeStorage: protection.codeStorage)
                                                                
        _ = MainRepositoryImpl(
            pushNotifications: PushNotifications(app: UIApplication.shared),
            cameraPermissions: CameraPermissions(),
            security: security,
            protectionModule: protection,
            storage: storage,
            timerHandler: TokenHandler.timer,
            counterHandler: TokenHandler.counter,
            timeVerificationController: TimeVerificationController(),
            cloudHandler: SyncInstance.getCloudHandler(),
            logDataChange: SyncInstance.logDataChange,
            serviceNameTranslation: serviceNameTranslation,
            syncMigration: SyncInstance.getSyncMigrationHandler(),
            watchPairing: SyncInstance.getWatchPairHandler()
        )
        // Until then the widget showed that the data is unavailable
        if LocalStoragePreflight.didChangeStores {
            _shared.reloadWidgets()
        }
    }

    init(
        pushNotifications: PushNotifications,
        cameraPermissions: CameraPermissions,
        security: SecurityProtocol,
        protectionModule: Protection,
        storage: Storage,
        timerHandler: TimerHandler,
        counterHandler: CounterHandler,
        timeVerificationController: TimeVerificationController,
        cloudHandler: CloudHandlerType,
        logDataChange: LogDataChange,
        serviceNameTranslation: String,
        syncMigration: SyncMigrationHandling,
        watchPairing: WatchPairHandling
    ) {
        self.service = storage.service
        self.pushNotifications = pushNotifications
        self.cameraPermissions = cameraPermissions
        self.security = security
        self.protectionModule = protectionModule
        self.storage = storage
        self.timerHandler = timerHandler
        self.counterHandler = counterHandler
        self.timeVerificationController = timeVerificationController
        self.categoryHandler = storage.category
        self.sectionHandler = storage.section
        self.cloudHandler = cloudHandler
        self.extensionsStorage = protectionModule.extensionsStorage
        let userDefaultsRepository = UserDefaultsRepositoryImpl()
        self.userDefaultsRepository = userDefaultsRepository
        let syncErrorRecorder = SyncErrorRecorder(storage: userDefaultsRepository)
        self.syncErrorRecorder = syncErrorRecorder
        self.logDataChange = logDataChange
        self.serviceNameTranslation = serviceNameTranslation
        self.syncMigration = syncMigration
        self.watchPairing = watchPairing
        
        storageRepository = storage.storageRepository
        timeVerificationController.log = { value in Log(value, module: .counter) }
        hasIncorrectCode = false
        security.interactor = AppLockStateInteractor(mainRepository: self)
        MainRepositoryImpl._shared = self
        
        // From the start of the app, whatever is on the screen: an error that ends the backup is kept for later
        cloudHandler.registerForStateChange(
            { syncErrorRecorder.stateChanged($0.toCloudState) },
            with: "SyncErrorRecorder"
        )
        
        timeVerificationController.offsetUpdated = { [weak self] in
            self?.timerHandler.setOffset(offset: $0)
            self?.cloudHandler.setTimeOffset($0)
            self?.reloadWidgets()
        }

        storage.addUserPresentableError { [weak self] error in
            self?.storageError?(error)
        }
    }
}
