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
import Protection
import Sync

extension MainRepositoryImpl {
    func export(with password: String?, finished: @escaping (URL?) -> Void) {
        guard let appVersion, let versionDecoded = appVersion.splitVersion() else {
            Log("Exporting: can't get app version or split it")
            finished(nil)
            return
        }
        let appCode = versionDecoded.code
        
        let groups = sectionHandler.getAllSections().map {
            ExchangeData5.Group(
                id: $0.sectionID,
                name: $0.name,
                isExpanded: !$0.isCollapsed,
                updatedAt: ($0.modificationDate ?? $0.creationDate).exchangeTimestamp
            )
        }
        // A backup carries neither the services from the trash nor the deletion records
        let tree = ExchangeData5.Tree(services: packServices(), groups: groups, deleted: nil)
        let fileURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(createFileName())
        
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Self.writeExport(
                tree,
                password: password,
                appCode: appCode,
                appVersion: appVersion,
                fileURL: fileURL
            )
            DispatchQueue.main.async {
                finished(result)
            }
        }
    }
}

private extension MainRepositoryImpl {
    static func writeExport(
        _ tree: ExchangeData5.Tree,
        password: String?,
        appCode: Int,
        appVersion: String,
        fileURL: URL
    ) -> URL? {
        guard let encoded = ExchangeFileV5.encode(
            tree,
            password: password,
            appVersionCode: appCode,
            appVersionName: appVersion
        ) else {
            Log("Exporting: can't create the file content")
            return nil
        }

        do {
            try encoded.write(to: fileURL)
        } catch {
            Log("Exporting: Can't save exported file, error: \(error)")
            return nil
        }

        return fileURL
    }
}

private extension MainRepositoryImpl {
    func createFileName() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let date = dateFormatter.string(from: Date())
        return "\(ExchangeConsts.fileNameStart)\(date)\(ExchangeConsts.fileNameEnd)"
    }
    
    func packServices() -> [ExchangeData5.Service] {
        let services = storageRepository.listAllWithingCategories(for: nil, sorting: .manual, ids: [])
        return services.map { categoryData -> [ExchangeData5.Service] in
            let sectionID = categoryData.section?.sectionID
            let serviceList = categoryData.services
            return serviceList.enumerated().map { index, s in
                let badge: ExchangeData5.Service.Badge? = {
                    guard let color = s.badgeColor?.toExportString else { return nil }
                    return .init(color: color)
                }()
                let icon: ExchangeData5.Service.Icon = {
                    let iconType: ExchangeData2.IconTypeString = {
                        switch s.iconType {
                        case .brand: return .iconCollection
                        case .label: return .label
                        }
                    }()
                    let label: ExchangeData5.Service.Icon.Label? = .init(
                        text: s.labelTitle,
                        backgroundColor: s.labelColor.toExportString
                    )

                    return .init(
                        selected: iconType.rawValue,
                        label: label,
                        iconCollection: .init(id: s.iconTypeID.uuidString)
                    )
                }()
                return ExchangeData5.Service(
                    name: s.name,
                    secret: ServicePortableID.normalized(s.secret),
                    serviceTypeID: s.serviceTypeID?.uuidString,
                    order: .init(position: index),
                    otp: .init(
                        account: s.additionalInfo,
                        issuer: s.rawIssuer,
                        digits: s.tokenLength.rawValue,
                        period: s.tokenPeriod?.rawValue,
                        algorithm: s.algorithm.rawValue,
                        counter: s.counter,
                        tokenType: s.tokenType.rawValue,
                        source: s.source.exchangeValue,
                        link: s.otpAuth
                    ),
                    updatedAt: s.modifiedAt.exchangeTimestamp,
                    badge: badge,
                    icon: icon,
                    groupId: sectionID?.uuidString
                )
            }
        }
        .reduce([ExchangeData5.Service](), +)
    }
}

private extension VersionDecoded {
    var code: Int { self.major * 10000 + self.minor * 100 + self.fix }
}
