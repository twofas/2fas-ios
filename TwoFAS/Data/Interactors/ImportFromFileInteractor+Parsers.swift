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
import Protection
import Sync

extension ImportFromFileInteractor {
    // MARK: 2FAS Parsing
    
    func checkTwoFAS(_ data: ExchangeDataFormat) -> ImportFromFileTwoFASCheck {
        Log("ImportFromFileInteractor - checkTwoFAS", module: .interactor)
        guard data.schemaVersion <= ExchangeConsts.schemaVersion else {
            Log("ImportFromFileInteractor - checkTwoFAS - newerSchema", module: .interactor)
            return .newerSchema
        }
        if data.isEncrypted {
            Log("ImportFromFileInteractor - checkTwoFAS - encrypted", module: .interactor)
            return .encrypted
        }
        Log("ImportFromFileInteractor - checkTwoFAS - unencrypted", module: .interactor)
        return .unencrypted
    }
    
    func decryptTwoFAS(
        _ data: ExchangeDataFormat,
        password: String,
        completion: @escaping (ImportFromFileTwoFASDecrypt) -> Void
    ) {
        Log("ImportFromFileInteractor - decryptTwoFAS", module: .interactor)
        DispatchQueue.global(qos: .userInitiated).async {
            let result = self.decryptTwoFASSync(data, password: password)
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
    private func decryptTwoFASSync(_ data: ExchangeDataFormat, password: String) -> ImportFromFileTwoFASDecrypt {
        if case .twoFASV5(let file) = data {
            switch ExchangeFileV5.decrypt(file, password: password) {
            case .success(let tree):
                Log("ImportFromFileInteractor - decryptTwoFAS - success", module: .interactor)
                return .success(.twoFASV5(tree))
            case .wrongPassword:
                Log("ImportFromFileInteractor - decryptTwoFAS - wrongPassword", module: .interactor)
                return .wrongPassword
            case .cantReadFile:
                Log("ImportFromFileInteractor - decryptTwoFAS - cantReadFile", module: .interactor)
                return .cantReadFile
            }
        }
        let decryption = ExchangeFileEncryption()
        guard let reference = data.reference, let servicesEncrypted = data.servicesEncrypted else {
            Log("ImportFromFileInteractor - decryptTwoFAS - cantReadFile", module: .interactor)
            return .cantReadFile
        }
        let decryptedData = decryption.decrypt(
            password: password,
            encodedData: servicesEncrypted,
            encodedReference: reference
        )
        guard let decyptedData = decryptedData else {
            Log("ImportFromFileInteractor - decryptTwoFAS - wrongPassword", module: .interactor)
            return .wrongPassword
        }
        guard let result = data.parse(data: decyptedData, using: jsonDecoder) else {
            Log("ImportFromFileInteractor - decryptTwoFAS - cantReadFile - 2", module: .interactor)
            return .cantReadFile
        }
        Log("ImportFromFileInteractor - decryptTwoFAS - success", module: .interactor)
        return .success(result)
    }
    
    func parseSectionsTwoFAS(_ data: ExchangeDataFormat, services: ExchangeDataServices) -> [CommonSectionData] {
        data.parseGroups(for: services)
    }
    
    func parseTwoFASServices(with services: ExchangeDataServices, sections: [CommonSectionData]) -> [ServiceData] {
        switch services {
        case .twoFAS(let servicesList):
            return parseTwoFASServicesV12(with: servicesList, sections: sections)
        case .twoFASV34(let servicesList):
            return parseTwoFASServicesV34(with: servicesList, sections: sections)
        case .twoFASV5(let tree):
            return parseTwoFASServicesV34(with: tree.services.map(\.legacy), sections: sections)
        }
    }
    
    func parseTwoFASServicesV12(with services: [ExchangeData.Service], sections: [CommonSectionData]) -> [ServiceData] {
        Log("Parsing 2FAS Backup File V12", module: .interactor)
        let date = Date()
        return services
            .sorted { $0.order.position < $1.order.position }
            .compactMap { item in
                let modificationDate: Date = {
                    guard let updatedAt = item.updatedAt else { return date }
                    return Date(timeIntervalSince1970: TimeInterval(Double(updatedAt) / 1000.0))
                }()
                let icon: ExchangeData.Icon? = item.icon
                let iconType: IconType = {
                    guard let icon else { return .brand }
                    let iconType = icon.selected
                    switch iconType {
                    case .brand: return IconType.brand
                    case .label: return IconType.label
                    }
                }()
                let iconTypeID: IconTypeID = {
                    guard let iconString = icon?.brand?.id else { return .default }
                    return serviceDefinitionInteractor.findLegacyIcon(using: iconString) ?? .default
                }()
                let labelColor: TintColor = {
                    guard let colorString = icon?.label?.backgroundColor,
                          let tintColor = TintColor.fromImportString(colorString) else { return .random }
                    return tintColor
                }()
                let labelTitle: String = {
                    if let title = icon?.label?.text {
                        return title
                    }
                    return item.name.twoLetters
                }()
                let badgeColor: TintColor? = {
                    guard let colorString = item.badge?.color else { return nil }
                    return TintColor.fromImportString(colorString)
                }()
                
                let sectionID: UUID? = {
                    guard let groupId = item.groupId, let secID = UUID(uuidString: groupId),
                          sections.contains(where: { $0.sectionID == secID.uuidString }) else { return nil }
                    return secID
                }()
                
                let secret = item.secret.sanitazeSecret()
                guard secret.isValidSecret(),
                      let period = Period.createIfSupported(item.otp.period),
                      let digits = Digits.createIfSupported(item.otp.digits),
                      let algorithm = Algorithm.createIfSupported(item.otp.algorithm),
                      let tokenType = TokenType.createIfSupported(item.otp.tokenType)
                else { return nil }

                return ServiceData(
                    name: item.name.sanitazeName(),
                    secret: secret,
                    serviceTypeID: serviceDefinitionInteractor.findLegacyService(using: item.type),
                    additionalInfo: item.otp.account?.sanitizeInfo(),
                    rawIssuer: item.otp.issuer,
                    modifiedAt: modificationDate,
                    createdAt: modificationDate,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: badgeColor,
                    iconType: iconType,
                    iconTypeID: iconTypeID,
                    labelColor: labelColor,
                    labelTitle: labelTitle,
                    algorithm: algorithm,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: item.otp.counter,
                    tokenType: tokenType,
                    source: .link,
                    otpAuth: nil,
                    order: item.order.position,
                    sectionID: sectionID
                )
            }
    }
    
    func parseTwoFASServicesV34(
        with services: [ExchangeData2.Service],
        sections: [CommonSectionData]
    ) -> [ServiceData] {
        Log("Parsing 2FAS Backup File V3/V4/V5", module: .interactor)
        let date = Date()
        return services
            .sorted { $0.order.position < $1.order.position }
            .compactMap { item in
                let modificationDate: Date = {
                    guard let updatedAt = item.updatedAt else { return date }
                    return Date(timeIntervalSince1970: TimeInterval(Double(updatedAt) / 1000.0))
                }()
                let creationDate: Date = {
                    guard let createdAt = item.createdAt else { return modificationDate }
                    return Date(timeIntervalSince1970: TimeInterval(Double(createdAt) / 1000.0))
                }()
                let itemServiceTypeID: ServiceTypeID? = {
                    if let id = item.serviceTypeID {
                        return UUID(uuidString: id)
                    }
                    return nil
                }()
                let icon: ExchangeData2.Icon? = item.icon
                let iconType: IconType = {
                    guard let icon else { return .brand }
                    let iconType = icon.selected
                    switch iconType {
                    case .iconCollection: return IconType.brand
                    case .label: return IconType.label
                    }
                }()
                let iconTypeID: IconTypeID = {
                    guard let iconString = icon?.iconCollection.id else { return .default }
                    return UUID(uuidString: iconString) ?? .default
                }()
                let labelColor: TintColor = {
                    guard let colorString = icon?.label?.backgroundColor,
                          let tintColor = TintColor.fromImportString(colorString) else { return .random }
                    return tintColor
                }()
                let labelTitle: String = {
                    if let title = icon?.label?.text {
                        return title
                    }
                    return item.name.twoLetters
                }()
                let badgeColor: TintColor? = {
                    guard let colorString = item.badge?.color else { return nil }
                    return TintColor.fromImportString(colorString)
                }()
                let otpAuth: String? = item.otp.link
                
                let sectionID: UUID? = {
                    guard let groupId = item.groupId, let secID = UUID(uuidString: groupId),
                          sections.contains(where: { $0.sectionID == secID.uuidString }) else { return nil }
                    return secID
                }()
                
                let secret = item.secret.sanitazeSecret()
                guard secret.isValidSecret(),
                      let period = Period.createIfSupported(item.otp.period),
                      let digits = Digits.createIfSupported(item.otp.digits),
                      let algorithm = Algorithm.createIfSupported(item.otp.algorithm),
                      let tokenType = TokenType.createIfSupported(item.otp.tokenType)
                else { return nil }

                return ServiceData(
                    name: item.name.sanitazeName(),
                    secret: secret,
                    serviceTypeID: itemServiceTypeID,
                    additionalInfo: item.otp.account?.sanitizeInfo(),
                    rawIssuer: item.otp.issuer,
                    modifiedAt: modificationDate,
                    createdAt: creationDate,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: badgeColor,
                    iconType: iconType,
                    iconTypeID: iconTypeID,
                    labelColor: labelColor,
                    labelTitle: labelTitle,
                    algorithm: algorithm,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: item.otp.counter,
                    tokenType: tokenType,
                    source: .link,
                    otpAuth: otpAuth,
                    order: item.order.position,
                    sectionID: sectionID
                )
            }
    }
    
    func parseAEGIS(_ data: AEGISData) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseAEGIS", module: .interactor)
        let date = Date()
        var current = Set<String>()
        return data.db.entries
            .filter({ entry in
                self.shouldImport(&current, secret: entry.info.secret)
            })
            .compactMap { entry -> ServiceData? in
                guard let digits = Digits(rawValue: entry.info.digits),
                      entry.info.secret.isValidSecret()
                else { return nil }
                
                var period: Period?
                
                if let perdiodValue = entry.info.period {
                    guard let periodParsed = Period(rawValue: perdiodValue) else { return nil }
                    period = periodParsed
                }
                
                let secret = entry.info.secret.sanitazeSecret()
                guard secret.isValidSecret() else { return nil }
                
                let serviceDef = serviceDefinitionInteractor.findService(using: entry.issuer)
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()
                let name: String = {
                    if let name = serviceDef?.name.sanitazeName() {
                        return name
                    }
                    return entry.issuer.sanitazeName()
                }()
                let additionalInfo: String? = {
                    if !entry.name.isEmpty {
                        return entry.name.sanitizeInfo()
                    }
                    return entry.note?.sanitizeInfo()
                }()
                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: additionalInfo,
                    rawIssuer: entry.issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: entry.name.twoLetters,
                    algorithm: entry.info.algo.toAlgoritm,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: entry.info.counter,
                    tokenType: entry.type.toTokenType,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }
    
    func parseLastPass(_ data: LastPassData) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseLastPass", module: .interactor)
        
        var current = Set<String>()
        
        return data.accounts
            .filter({ entry in
                self.shouldImport(&current, secret: entry.secret)
            })
            .compactMap { acc in
                guard let digits = Digits(rawValue: acc.digits),
                      let period = Period(rawValue: acc.timeStep),
                      let algo = Algorithm(rawValue: acc.algorithm.uppercased()),
                      acc.secret.isValidSecret()
                else { return nil }

                let secret = acc.secret.sanitazeSecret()
                guard secret.isValidSecret() else { return nil }

                let serviceDef = serviceDefinitionInteractor.findService(using: acc.issuerName)
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()
                return ServiceData(
                    name: serviceDef?.name ?? acc.issuerName,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: acc.userName.sanitazeName(),
                    rawIssuer: acc.issuerName,
                    modifiedAt: acc.creationTimestamp,
                    createdAt: acc.creationTimestamp,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: acc.userName.twoLetters,
                    algorithm: algo,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: 0,
                    tokenType: .totp,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }
    
    func parseRaivo(_ data: [RaivoData]) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseRaivo", module: .interactor)
        
        let date = Date()
        var current = Set<String>()
        
        return data
            .filter({ entry in
                self.shouldImport(&current, secret: entry.secret)
            })
            .compactMap { acc in
                guard
                    let rawDigits = Int(acc.digits),
                    let digits = Digits(rawValue: rawDigits),
                    let kind = TokenType(rawValue: acc.kind.uppercased()),
                    let algo = Algorithm(rawValue: acc.algorithm.uppercased()),
                    let counter = Int(acc.counter),
                    let rawTimer = Int(acc.timer),
                    let period = Period(rawValue: rawTimer)
                else { return nil }
                
                let secret = acc.secret.sanitazeSecret()
                guard secret.isValidSecret() else { return nil }
                
                let name: String = {
                    let name = acc.issuer.sanitazeName()
                        .replacingOccurrences(of: "+", with: " ")
                    if name.isEmpty {
                        return modifyInteractor.createNameForUnknownService()
                    }
                    return name
                }()
                
                let serviceDef = serviceDefinitionInteractor.findService(using: acc.issuer)
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()
                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: acc.account.sanitizeInfo(),
                    rawIssuer: acc.issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: name.twoLetters,
                    algorithm: algo,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: counter,
                    tokenType: kind,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }
    
    func parseAndOTP(_ data: [AndOTPData]) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseAndOTP", module: .interactor)
        
        let date = Date()
        var current = Set<String>()
        
        return data
            .filter({ entry in
                self.shouldImport(&current, secret: entry.secret)
            })
            .compactMap { acc -> ServiceData? in
                let secret = acc.secret.sanitazeSecret()
                
                guard secret.isValidSecret() else { return nil }
                
                let issuer = acc.issuer
                let additionalInfo = acc.label?.sanitizeInfo()
                
                guard let digits = Digits.createIfSupported(acc.digits),
                      let kind = TokenType.createIfSupported(acc.type),
                      let algo = Algorithm.createIfSupported(acc.algorithm),
                      let period = Period.createIfSupported(acc.period)
                else { return nil }

                let counter = acc.counter ?? 0

                let name: String = {
                    if let name = issuer?.sanitazeName()
                        .replacingOccurrences(of: "+", with: " "), !name.isEmpty {
                        return name
                    }
                    return modifyInteractor.createNameForUnknownService()
                }()
                
                let serviceDef: ServiceDefinition? = {
                    if let issuer {
                        return serviceDefinitionInteractor.findService(using: issuer)
                    }
                    return nil
                }()
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()
                
                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: additionalInfo,
                    rawIssuer: issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: name.twoLetters,
                    algorithm: algo,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: counter,
                    tokenType: kind,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }
    
    func importFromAuthenticatorProFileFormat(_ data: Data) -> ImportFromFileAuthenticatorPro {
        guard let string = String(data: data, encoding: .utf8) else { return .cantReadFile }
        var current = Set<String>()
        
        let lines = string.split(separator: "\n")
            .map({ String($0) })
            .compactMap({ URL(string: $0) })
            .filter({ $0.scheme == "otpauth" })
        
        let codes = lines.compactMap({ Code.parseURL($0) })
            .filter({ entry in
                self.shouldImport(&current, secret: entry.secret)
            })
        guard !codes.isEmpty else { return .cantReadFile }
        
        let codesSteam = codes.map({
            var code = $0
            return code.transformIfSteam()
        })

        return .success(codesSteam)
    }

    func importFromEnteFileFormat(_ data: Data) -> [Code]? {
        guard let string = String(data: data, encoding: .utf8), string.contains("codeDisplay=") else {
            return nil
        }
        var current = Set<String>()

        let lines = string.split(separator: "\n")
            .map({ String($0) })
            .compactMap({ URL(string: $0) })
            .filter({ $0.scheme == "otpauth" })

        let codes = lines.compactMap({ Code.parseURL($0) })
            .filter({ entry in
                self.shouldImport(&current, secret: entry.secret)
            })
        guard !codes.isEmpty else { return nil }

        return codes.map({
            var code = $0
            return code.transformIfSteam()
        })
    }

    func parseEnte(_ data: [Code]) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseEnte", module: .interactor)

        let date = Date()
        var current = Set<String>()

        return data
            .filter({ entry in
                self.shouldImport(&current, secret: entry.secret)
            })
            .compactMap { code -> ServiceData? in
                let secret = code.secret.sanitazeSecret()

                guard secret.isValidSecret() else { return nil }

                let issuer = code.issuer
                let additionalInfoArray = code.label?.sanitizeInfo().split(separator: ":")
                let additionalInfo: String? = {
                    if let service = additionalInfoArray?[safe: 1], !service.isEmpty {
                        return String(service)
                    }
                    return nil
                }()
                let digits = code.digits ?? .defaultValue
                let kind = code.tokenType
                let algo = code.algorithm ?? .defaultValue
                let counter = code.counter ?? 0
                let period = code.period ?? .defaultValue

                let name: String = {
                    if let name = issuer?.sanitazeName()
                        .replacingOccurrences(of: "+", with: " "), !name.isEmpty {
                        return name
                    }
                    return modifyInteractor.createNameForUnknownService()
                }()

                let serviceDef: ServiceDefinition? = {
                    if let issuer {
                        return serviceDefinitionInteractor.findService(using: issuer)
                    }
                    return nil
                }()
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()

                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: additionalInfo,
                    rawIssuer: issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: name.twoLetters,
                    algorithm: algo,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: counter,
                    tokenType: kind,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }

    func parseAuthenticatorPro(_ data: [Code]) -> [ServiceData] {
        Log("ImportFromFileInteractor - AutenticatorPro", module: .interactor)
        
        let date = Date()
        var current = Set<String>()
        
        return data
            .filter({ entry in
                self.shouldImport(&current, secret: entry.secret)
            })
            .compactMap { code -> ServiceData? in
                let secret = code.secret.sanitazeSecret()
                
                guard secret.isValidSecret() else { return nil }
                
                let issuer = code.issuer
                let additionalInfo = code.label?.sanitizeInfo()
                let digits = code.digits ?? .defaultValue
                let kind = code.tokenType
                let algo = code.algorithm ?? .defaultValue
                let counter = code.counter ?? 0
                let period = code.period ?? .defaultValue
                
                let name: String = {
                    if let name = issuer?.sanitazeName()
                        .replacingOccurrences(of: "+", with: " "), !name.isEmpty {
                        return name
                    }
                    return modifyInteractor.createNameForUnknownService()
                }()
                
                let serviceDef: ServiceDefinition? = {
                    if let issuer {
                        return serviceDefinitionInteractor.findService(using: issuer)
                    }
                    return nil
                }()
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()
                
                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: additionalInfo,
                    rawIssuer: issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: name.twoLetters,
                    algorithm: algo,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: counter,
                    tokenType: kind,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }
    
    func parseProton(_ data: ProtonData) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseProton", module: .interactor)

        let date = Date()
        var current = Set<String>()

        return data.entries
            .compactMap { entry -> ServiceData? in
                guard let url = URL(string: entry.content.uri),
                      let code = Code.parseURL(url)
                else { return nil }

                let secret = code.secret.sanitazeSecret()
                guard secret.isValidSecret(), shouldImport(&current, secret: secret) else { return nil }

                let issuer = code.issuer
                let digits = code.digits ?? .defaultValue
                let kind = code.tokenType
                let algo = code.algorithm ?? .defaultValue
                let counter = code.counter ?? 0
                let period = code.period ?? .defaultValue

                let name: String = {
                    if let issuer = issuer?.sanitazeName(), !issuer.isEmpty {
                        return issuer
                    }
                    let name = entry.content.name.sanitazeName()
                    if !name.isEmpty {
                        return name
                    }
                    return modifyInteractor.createNameForUnknownService()
                }()

                let additionalInfo = code.label?.sanitizeInfo()

                let serviceDef: ServiceDefinition? = {
                    if let issuer {
                        return serviceDefinitionInteractor.findService(using: issuer)
                    }
                    return nil
                }()
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()

                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: additionalInfo,
                    rawIssuer: issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: name.twoLetters,
                    algorithm: algo,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: counter,
                    tokenType: kind,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }

    func parseBitwarden(_ data: BitwardenData) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseBitwarden, source: \(data.source)", module: .interactor)

        let date = Date()
        var current = Set<String>()

        return (data.items ?? [])
            .compactMap { item -> ServiceData? in
                guard let totp = item.login?.totp?.trimmingCharacters(in: .whitespacesAndNewlines),
                      !totp.isEmpty,
                      let code = parseBitwardenTOTP(totp)
                else { return nil }

                let secret = code.secret.sanitazeSecret()
                guard secret.isValidSecret(), shouldImport(&current, secret: secret) else {
                    return nil
                }

                let issuer = code.issuer?.sanitazeName().nilIfEmpty
                let itemName = item.name?.sanitazeName().nilIfEmpty
                let account = code.label.flatMap { bitwardenAccount(fromLabel: $0, issuer: issuer) }
                let username = item.login?.username?.sanitizeInfo().nilIfEmpty

                let name: String
                let additionalInfo: String?
                switch data.source {
                case .authenticator:
                    // Authenticator keeps the QR code's issuer, item name is secondary
                    name = issuer ?? itemName ?? modifyInteractor.createNameForUnknownService()
                    additionalInfo = account ?? username
                case .passwordManager:
                    // Password Manager item name is set by the user and describes the login it belongs to.
                    // Issuer stored in the TOTP URI may point to a different service (or be missing)
                    name = itemName ?? issuer ?? modifyInteractor.createNameForUnknownService()
                    additionalInfo = username ?? account
                }

                let serviceDef: ServiceDefinition? = {
                    let candidates: [String] = {
                        switch data.source {
                        case .authenticator: return [issuer, itemName].compactMap { $0 }
                        case .passwordManager: return [itemName, issuer].compactMap { $0 }
                        }
                    }()
                    for candidate in candidates {
                        if let service = serviceDefinitionInteractor.findService(using: candidate) {
                            return service
                        }
                    }
                    for domain in bitwardenDomains(from: item.login?.uris) {
                        if let service = serviceDefinitionInteractor.findServices(domain: domain).first {
                            return service
                        }
                    }
                    return nil
                }()
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()
                
                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: additionalInfo,
                    rawIssuer: code.issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: code.period ?? .defaultValue,
                    tokenLength: code.digits ?? .defaultValue,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: name.twoLetters,
                    algorithm: code.algorithm ?? .defaultValue,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: code.counter ?? 0,
                    tokenType: code.tokenType,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }

    /// Bitwarden stores TOTP as one of: `otpauth://` URI, `steam://SECRET` or a bare Base32 secret
    private func parseBitwardenTOTP(_ totp: String) -> Code? {
        let steamPrefix = "steam://"
        if totp.lowercased().hasPrefix("otpauth://") {
            guard let url = URL(string: totp) else { return nil }
            return Code.parseURL(url)
        }
        if totp.lowercased().hasPrefix(steamPrefix) {
            let secret = String(totp.dropFirst(steamPrefix.count))
            return Code(
                issuer: "Steam",
                label: nil,
                secret: secret,
                period: .period30,
                digits: .digits5,
                algorithm: .SHA1,
                tokenType: .steam,
                counter: nil,
                otpAuth: nil
            )
        }
        guard !totp.contains("://") else { return nil }
        return Code(
            issuer: nil,
            label: nil,
            secret: totp,
            period: nil,
            digits: nil,
            algorithm: nil,
            tokenType: .totp,
            counter: nil,
            otpAuth: nil
        )
    }

    /// otpauth label has format `Issuer:account` or `account`
    private func bitwardenAccount(fromLabel label: String, issuer: String?) -> String? {
        let decoded = label.removingPercentEncoding ?? label
        var account = decoded
        if let separator = decoded.firstIndex(of: ":") {
            let prefix = decoded[..<separator].trimmingCharacters(in: .whitespaces)
            if issuer == nil || prefix.caseInsensitiveCompare(issuer ?? "") == .orderedSame {
                account = String(decoded[decoded.index(after: separator)...])
            }
        }
        return account.sanitizeInfo().nilIfEmpty
    }

    private func bitwardenDomains(from uris: [BitwardenData.Item.Login.URI]?) -> [String] {
        (uris ?? []).compactMap { entry -> String? in
            guard let uri = entry.uri?.trimmingCharacters(in: .whitespacesAndNewlines), !uri.isEmpty else {
                return nil
            }
            let withScheme = uri.contains("://") ? uri : "https://\(uri)"
            guard let host = URLComponents(string: withScheme)?.host?.lowercased(), host.contains(".") else {
                return nil
            }
            return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
        }
    }

    func importFromBitwardenCSVFileFormat(_ data: Data) -> BitwardenData? {
        guard let string = String(data: data, encoding: .utf8) else { return nil }

        let rows = parseCSVRows(string)
        guard let header = rows.first else { return nil }

        let columns = header.map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
        guard let totpIndex = columns.firstIndex(of: "login_totp") else { return nil }
        let nameIndex = columns.firstIndex(of: "name")
        let usernameIndex = columns.firstIndex(of: "login_username")
        let uriIndex = columns.firstIndex(of: "login_uri")
        // Password Manager CSV contains password column, Authenticator CSV does not
        let source: BitwardenData.Source = columns.contains("login_password") ? .passwordManager : .authenticator

        func value(_ row: [String], _ index: Int?) -> String? {
            guard let index, index < row.count else { return nil }
            return row[index]
        }

        let items: [BitwardenData.Item] = rows.dropFirst().compactMap { row in
            guard totpIndex < row.count else { return nil }
            let totp = row[totpIndex].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !totp.isEmpty else { return nil }
            return BitwardenData.Item(
                name: value(row, nameIndex),
                login: BitwardenData.Item.Login(
                    totp: totp,
                    username: value(row, usernameIndex),
                    uris: value(row, uriIndex)?
                        .split(separator: ",")
                        .map { BitwardenData.Item.Login.URI(uri: String($0)) }
                )
            )
        }

        return BitwardenData(encrypted: false, items: items, source: source)
    }

    func parseOnePassword(_ data: [OnePasswordData]) -> [ServiceData] {
        Log("ImportFromFileInteractor - parseOnePassword", module: .interactor)

        let date = Date()
        var current = Set<String>()

        return data
            .compactMap { item -> ServiceData? in
                guard let url = URL(string: item.otpAuth),
                      let code = Code.parseURL(url)
                else { return nil }

                let secret = code.secret.sanitazeSecret()
                guard secret.isValidSecret(), shouldImport(&current, secret: secret) else { return nil }

                let issuer = code.issuer
                let digits = code.digits ?? .defaultValue
                let kind = code.tokenType
                let algo = code.algorithm ?? .defaultValue
                let counter = code.counter ?? 0
                let period = code.period ?? .defaultValue

                let name: String = {
                    if let title = item.title?.sanitazeName(), !title.isEmpty {
                        return title
                    }
                    if let issuer = issuer?.sanitazeName(), !issuer.isEmpty {
                        return issuer
                    }
                    if let label = code.label?.sanitazeName(), !label.isEmpty {
                        return label
                    }
                    return modifyInteractor.createNameForUnknownService()
                }()

                let additionalInfo: String? = {
                    if let username = item.username, !username.isEmpty {
                        return username.sanitizeInfo()
                    }
                    if let label = code.label, !label.isEmpty {
                        return label.sanitizeInfo()
                    }
                    return nil
                }()

                let serviceDef: ServiceDefinition? = {
                    if let issuer {
                        return serviceDefinitionInteractor.findService(using: issuer)
                    }
                    return nil
                }()
                let iconTypeID = serviceDef?.iconTypeID
                let iconType: IconType = {
                    if iconTypeID == nil {
                        return .label
                    }
                    return .brand
                }()

                return ServiceData(
                    name: name,
                    secret: secret,
                    serviceTypeID: serviceDef?.serviceTypeID,
                    additionalInfo: additionalInfo,
                    rawIssuer: issuer,
                    modifiedAt: date,
                    createdAt: date,
                    tokenPeriod: period,
                    tokenLength: digits,
                    badgeColor: nil,
                    iconType: iconType,
                    iconTypeID: iconTypeID ?? .default,
                    labelColor: .random,
                    labelTitle: name.twoLetters,
                    algorithm: algo,
                    isTrashed: false,
                    trashingDate: nil,
                    counter: counter,
                    tokenType: kind,
                    source: .link,
                    otpAuth: nil,
                    order: nil,
                    sectionID: nil
                )
            }
    }

    func importFromOnePasswordCSVFileFormat(_ data: Data) -> [OnePasswordData]? {
        guard let string = String(data: data, encoding: .utf8) else { return nil }

        let rows = parseCSVRows(string)
        guard let header = rows.first else { return nil }

        let columns = header.map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
        guard let otpAuthIndex = columns.firstIndex(of: "otpauth") else { return nil }
        let titleIndex = columns.firstIndex(of: "title")
        let usernameIndex = columns.firstIndex(of: "username")

        func value(_ row: [String], _ index: Int?) -> String? {
            guard let index, index < row.count else { return nil }
            return row[index]
        }

        return rows.dropFirst().compactMap { row -> OnePasswordData? in
            guard otpAuthIndex < row.count else { return nil }
            let otpAuth = row[otpAuthIndex].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !otpAuth.isEmpty else { return nil }
            return OnePasswordData(
                title: value(row, titleIndex),
                username: value(row, usernameIndex),
                otpAuth: otpAuth
            )
        }
    }

    private func parseCSVRows(_ text: String) -> [[String]] {
        var rows = [[String]]()
        var row = [String]()
        var field = ""
        var inQuotes = false
        let characters = Array(text)
        var index = 0

        while index < characters.count {
            let character = characters[index]
            if inQuotes {
                if character == "\"" {
                    if index + 1 < characters.count, characters[index + 1] == "\"" {
                        field.append("\"")
                        index += 1
                    } else {
                        inQuotes = false
                    }
                } else {
                    field.append(character)
                }
            } else {
                switch character {
                case "\"":
                    inQuotes = true
                case ",":
                    row.append(field)
                    field = ""
                case "\n":
                    row.append(field)
                    field = ""
                    rows.append(row)
                    row = []
                case "\r":
                    break
                default:
                    field.append(character)
                }
            }
            index += 1
        }

        row.append(field)
        rows.append(row)

        return rows.filter { !($0.count == 1 && $0[0].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
    }

    private func shouldImport(_ set: inout Set<String>, secret: String) -> Bool {
        if set.contains(secret) {
            return false
        }
        set.insert(secret)
        return true
    }
}

private extension AEGISData.Entry.Info.Algo {
    var toAlgoritm: Algorithm {
        switch self {
        case .sha1: return .SHA1
        case .sha256: return .SHA256
        case .sha512: return .SHA512
        }
    }
}

private extension AEGISData.Entry.EntryType {
    var toTokenType: TokenType {
        switch self {
        case .hotp: return .hotp
        case .totp: return .totp
        case .steam: return .steam
        }
    }
}

private extension Code {
    mutating func transformIfSteam() -> Self {
        if issuer == "Steam" {
            return Self(
                issuer: issuer,
                label: label,
                secret: secret,
                period: .period30,
                digits: .digits5,
                algorithm: .SHA1,
                tokenType: .steam,
                counter: nil,
                otpAuth: otpAuth
            )
        }
        return self
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
