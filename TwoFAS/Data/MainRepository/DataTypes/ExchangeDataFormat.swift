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
import Sync

public enum ExchangeDataFormat {
    case twoFAS(ExchangeData)
    case twoFASV34(ExchangeData2)
    case twoFASV5(ExchangeData5)
}

public enum ExchangeDataServices {
    case twoFAS([ExchangeData.Service])
    case twoFASV34([ExchangeData2.Service])
    /// Schema 5 keeps the groups next to the services, also when the file is encrypted
    case twoFASV5(ExchangeData5.Tree)
}

extension ExchangeDataFormat {
    var schemaVersion: Int {
        switch self {
        case .twoFAS(let exchangeData):
            return exchangeData.schemaVersion
        case .twoFASV34(let exchangeData):
            return exchangeData.schemaVersion
        case .twoFASV5(let exchangeData):
            return exchangeData.metadata.schemaVersion
        }
    }
    
    var isEncrypted: Bool {
        switch self {
        case .twoFAS(let exchangeData):
            return exchangeData.servicesEncrypted != nil && exchangeData.reference != nil
        case .twoFASV34(let exchangeData):
            return exchangeData.servicesEncrypted != nil && exchangeData.reference != nil
        case .twoFASV5(let exchangeData):
            return exchangeData.isEncrypted
        }
    }
    
    var reference: String? {
        switch self {
        case .twoFAS(let exchangeData):
            return exchangeData.reference
        case .twoFASV34(let exchangeData):
            return exchangeData.reference
        case .twoFASV5:
            return nil
        }
    }
    
    var servicesEncrypted: String? {
        switch self {
        case .twoFAS(let exchangeData):
            return exchangeData.servicesEncrypted
        case .twoFASV34(let exchangeData):
            return exchangeData.servicesEncrypted
        case .twoFASV5:
            return nil
        }
    }
    
    public var services: ExchangeDataServices {
        switch self {
        case .twoFAS(let exchangeData):
            return .twoFAS(exchangeData.services)
        case .twoFASV34(let exchangeData2):
            return .twoFASV34(exchangeData2.services)
        case .twoFASV5(let exchangeData):
            return .twoFASV5(exchangeData.data ?? .init(services: [], groups: [], deleted: nil))
        }
    }
    
    func parse(data: Data, using jsonDecoder: JSONDecoder) -> ExchangeDataServices? {
        switch self {
        case .twoFAS:
            guard let services = try? jsonDecoder.decode([ExchangeData.Service].self, from: data) else {
                return nil
            }
            return .twoFAS(services)
        case .twoFASV34:
            guard let services = try? jsonDecoder.decode([ExchangeData2.Service].self, from: data) else {
                return nil
            }
            return .twoFASV34(services)
        case .twoFASV5:
            guard let tree = try? jsonDecoder.decode(ExchangeData5.Tree.self, from: data) else {
                return nil
            }
            return .twoFASV5(tree)
        }
    }
    
    /// - Parameter services: The content of the file, decrypted if it was encrypted
    func parseGroups(for services: ExchangeDataServices) -> [CommonSectionData] {
        if case .twoFASV5(let tree) = services {
            var used = Set<String>()
            return tree.groups.compactMap { item in
                guard let id = UUID(uuidString: item.id), used.insert(id.uuidString).inserted else { return nil }
                let date = item.updatedAt.map { Date(exchangeTimestamp: $0) }
                return .init(
                    name: item.name,
                    sectionID: id.uuidString,
                    creationDate: date ?? Date(),
                    modificationDate: date,
                    isCollapsed: !item.isExpanded
                )
            }
        }
        switch self {
        case .twoFASV5:
            return []
        case .twoFAS(let exchangeData):
            return exchangeData.groups?
                .compactMap({ item in
                    guard let id = UUID(uuidString: item.id) else { return nil }
                    return .init(
                        name: item.name,
                        sectionID: id.uuidString,
                        creationDate: Date(),
                        modificationDate: nil,
                        isCollapsed: !item.isExpanded
                    )
                }) ?? []
        case .twoFASV34(let exchangeData):
            return exchangeData.groups?
                .compactMap({ item in
                    guard let id = UUID(uuidString: item.id) else { return nil }
                    return .init(
                        name: item.name,
                        sectionID: id.uuidString,
                        creationDate: Date(),
                        modificationDate: nil,
                        isCollapsed: !item.isExpanded
                    )
                }) ?? []
        }
    }
}
