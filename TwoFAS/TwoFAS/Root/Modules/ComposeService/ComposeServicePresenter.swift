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
import Storage

@Observable
final class ComposeServicePresenter {
    var serviceName = ""
    var additionalInfo = ""
    var iconType: IconType = .brand
    var iconTypeID: IconTypeID = .default
    var labelTitle = ServiceRules.defaultTwoLetters
    var labelColor: TintColor = .lightBlue
    var badgeColor: TintColor = .default
    var sectionTitle = ""
    var iconTypeName = ""
    var isSaveEnabled = false
    var isWebExtensionActive = false
    var autoFillAddressesCount = 0
    var revealedSecret: String?
    var isSetPINAlertPresented = false
    var serviceNameError: String?
    var additionalInfoError: String?

    private var isLocked = true
    private let flowController: ComposeServiceFlowControlling
    weak var router: ComposeServiceRouter?
    let interactor: ComposeServiceModuleInteracting
    private let freshlyAdded: Bool

    init(
        flowController: ComposeServiceFlowControlling,
        interactor: ComposeServiceModuleInteracting,
        freshlyAdded: Bool
    ) {
        self.flowController = flowController
        self.interactor = interactor
        self.freshlyAdded = freshlyAdded

        interactor.isDataCorrectNotifier = { [weak self] _ in self?.refreshStatus() }
    }
}

extension ComposeServicePresenter {
    var secretKeyMode: ComposeServiceSecretKeyMode {
        if let revealedSecret {
            return .revealed(revealedSecret)
        }
        if interactor.privateKey == nil {
            return .empty
        }
        if interactor.isSecretCopyingBlocked {
            return .hiddenNonCopyable
        }
        return .hidden
    }

    var isBrowserExtensionAllowed: Bool {
        interactor.isBrowserExtensionAllowed
    }

    var isAutoFillAddressesAvailable: Bool {
        interactor.isAutoFillAddressesAvailable
    }

    var isOtherSectionVisible: Bool {
        isBrowserExtensionAllowed || isAutoFillAddressesAvailable
    }

    var iconDetails: IconDetails {
        IconEditorValue(
            iconType: iconType,
            iconTypeID: iconTypeID,
            labelTitle: labelTitle,
            labelColor: labelColor
        ).iconDetails
    }

    func viewWillAppear() {
        reload()
    }

    func handleCancel() {
        flowController.toClose()
    }

    func handleSave() {
        guard interactor.isDataValid else { return }
        interactor.save()
        flowController.toClose()
    }

    func handleServiceNameUpdate(_ value: String) {
        interactor.setServiceName(value)
        validateServiceName()
    }

    func handleAdditionalInfoUpdate(_ value: String) {
        interactor.setAdditionalInfo(value)
        validateAdditionalInfo()
    }

    func handleBadgeColor(_ color: TintColor) {
        interactor.setBadgeColor(color)
        reload()
    }

    func handleEditIcon() {
        router?.showIconEditor(value: iconEditorValue, animated: true)
    }

    func handleAdvanced() {
        router?.showAdvancedSummary(settings: interactor.advancedSettings)
    }

    func handleBrowserExtension() {
        guard let secret = interactor.serviceData?.secret, interactor.webExtensionActive else { return }
        router?.showBrowserExtension(secret: secret)
    }

    func handleAutoFillAddresses() {
        guard let secret = interactor.serviceData?.secret, interactor.isAutoFillAddressesAvailable else { return }
        router?.showAutoFillAddresses(secret: secret)
    }

    func handleCategory() {
        router?.showCategorySelection(selectedSection: interactor.sectionID)
    }

    func handleAskForDeletition() {
        guard let serviceData = interactor.serviceData else { return }
        flowController.toDelete(serviceData: serviceData)
    }

    func handleReveal() {
        guard interactor.isPINSet else {
            isSetPINAlertPresented = true
            return
        }
        if isLocked {
            flowController.toLogin()
        }
    }

    func handleServicesWereUpdated(modified: [Secret]?, deleted: [Secret]?) {
        guard let secret = interactor.serviceData?.secret else { return }
        if let deleted, deleted.first(where: { $0 == secret }) != nil {
            flowController.toServiceWasDeleted()
        } else if let modified, modified.first(where: { $0 == secret }) != nil {
            guard !freshlyAdded else { return }
            flowController.toServiceWasModified()
        }
    }

    // MARK: - External controllers

    func handleSwitchToSetupPIN() {
        flowController.toSetupPIN()
    }

    func handleAuthorized() {
        guard let privateKey = interactor.privateKey else { return }
        isLocked = false
        revealedSecret = privateKey
    }

    func handleDeletition() {
        interactor.trashService()
        flowController.toClose()
    }

    func handlColorPickerDidSelectColor(_ color: TintColor) {
        interactor.setBadgeColor(color)
        reload()
    }

    func handleIconEditorSave(_ value: IconEditorValue) {
        interactor.setIconType(value.iconType)
        if value.iconType == .brand {
            interactor.setIconTypeID(value.iconTypeID ?? .default)
        }
        interactor.setLabel(value.labelTitle, labelColor: value.labelColor)
        reload()
    }

    func handleSectionSelected(_ sectionID: SectionID?) {
        interactor.setSectionID(sectionID)
        reload()
    }

    // MARK: Reveal menu
    func handleShowQRCode() {
        Task {
            guard let code = await interactor.createQRCode(size: Config.minQRCodeSize, margin: 0) else {
                Log("ComposeServicePresenter: Error while generating QR Code", severity: .error)
                return
            }
            Task { @MainActor in
                flowController.toShowQRCode(code: code)
            }
        }
    }

    func handleShareQRCode() {
        Task {
            guard let code = await interactor.createQRCode(size: Config.minQRCodeSize, margin: 0) else {
                Log("ComposeServicePresenter: Error while generating QR Code", severity: .error)
                return
            }
            Task { @MainActor in
                flowController.toShareQRCode(code: code)
            }
        }
    }

    func handleCopySecret() {
        interactor.copySecret()
        VoiceOver.say(T.Notifications.serviceKeyCopied)
        ToastPresenter.shared.presentServiceKeyCopied()
    }

    func handleCopyLink() {
        interactor.copyLink()
        VoiceOver.say(T.Notifications.linkCopied)
        ToastPresenter.shared.presentLinkCopied()
    }

    // MARK: - Start editing
    func handleToIconEditFromStart() {
        router?.showIconEditor(value: iconEditorValue, animated: false)
    }
}

private extension ComposeServicePresenter {
    var iconEditorValue: IconEditorValue {
        IconEditorValue(
            iconType: interactor.iconType,
            iconTypeID: interactor.iconTypeID,
            labelTitle: interactor.labelTitle,
            labelColor: interactor.labelColor
        )
    }

    func reload() {
        serviceName = interactor.serviceName ?? ""
        additionalInfo = interactor.additionalInfo ?? ""
        iconType = interactor.iconType
        iconTypeID = interactor.iconTypeID
        labelTitle = interactor.labelTitle
        labelColor = interactor.labelColor
        badgeColor = interactor.badgeColor
        sectionTitle = interactor.selectedSectionTitle ?? T.Tokens.myTokens
        iconTypeName = interactor.iconTypeName
        isWebExtensionActive = interactor.webExtensionActive
        autoFillAddressesCount = interactor.autoFillAddressesCount
        refreshStatus()
    }

    func refreshStatus() {
        isSaveEnabled = interactor.isDataValid && interactor.hasChanges
    }

    func validateServiceName() {
        let trimmed = serviceName.trim()
        if trimmed.isEmpty {
            serviceNameError = T.Tokens.serviceNameTooShort(ServiceRules.serviceNameMinLength)
        } else if trimmed.count > ServiceRules.serviceNameMaxLength {
            serviceNameError = T.Tokens.serviceNameTooLong(ServiceRules.serviceNameMaxLength)
        } else {
            serviceNameError = nil
        }
    }

    func validateAdditionalInfo() {
        if additionalInfo.count > ServiceRules.additionalInfoMaxLength {
            additionalInfoError = T.Commons.textLongTitle(ServiceRules.additionalInfoMaxLength)
        } else {
            additionalInfoError = nil
        }
    }
}
