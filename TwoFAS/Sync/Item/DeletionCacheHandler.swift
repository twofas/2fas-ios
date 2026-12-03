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
import CoreData
#if os(iOS)
import Common
#elseif os(watchOS)
import CommonWatch
#endif

/// The cache of the deletion records that are in the cloud (`RecordType.deletedService`, `.deletedSection`):
/// `DeletedServiceCacheEntity` and `DeletedSectionCacheEntity`.
final class DeletionCacheHandler {
    private let coreDataStack: CoreDataStack
    private var context: NSManagedObjectContext { coreDataStack.context }

    init(coreDataStack: CoreDataStack) {
        self.coreDataStack = coreDataStack
    }

    // MARK: - Services

    func listServices() -> [SyncDeletion] {
        DeletedServiceCacheEntity.listAll(on: context)
            .map { SyncDeletion(identifier: $0.identifier, deletedAt: $0.deletedAt, portableID: $0.portableID) }
            .sorted { $0.recordName < $1.recordName }
    }

    /// `ServicePortableID` of every deleted service the cloud knows it for – what names the deletions on other
    /// devices and platforms, also of the services this device never had
    func listServicePortableIDs() -> [(portableID: Data, deletedAt: Date)] {
        DeletedServiceCacheEntity.listAll(on: context).compactMap { entity in
            entity.portableID.map { ($0, entity.deletedAt) }
        }
    }

    /// The system fields of the record of the deletion. `nil` when it isn't cached or can't be opened.
    func serviceMetadata(identifier: Data) -> Data? {
        DeletedServiceCacheEntity.find(on: context, identifier: identifier).first?.metadata
    }

    /// `ServicePortableID` the cached record of the deletion has. `nil` when it isn't cached or has none.
    func servicePortableID(identifier: Data) -> Data? {
        DeletedServiceCacheEntity.find(on: context, identifier: identifier).first?.portableID
    }

    func updateOrCreateService(_ deletion: SyncDeletion, metadata: Data) {
        let existing = DeletedServiceCacheEntity.find(on: context, identifier: deletion.identifier).first
        let entity = existing ?? DeletedServiceCacheEntity.insert(into: context)
        entity.identifier = deletion.identifier
        entity.deletedAt = deletion.deletedAt
        do {
            // A record doesn't lose the identifier it had
            if let portableID = deletion.portableID {
                try entity.setPortableID(portableID)
            }
            try entity.setMetadata(metadata)
        } catch {
            Log("DeletionCacheHandler - can't seal the metadata of a deletion", module: .cloudSync, severity: .error)
            // The cache would miss the record
            if existing == nil {
                context.delete(entity)
            }
            ConstStorage.syncResetRequired = true
        }
    }

    func deleteService(identifier: Data) {
        DeletedServiceCacheEntity.find(on: context, identifier: identifier).forEach { context.delete($0) }
    }

    // MARK: - Sections

    /// - Parameter identifier: Gives the identifier of the deletion of a section by its ID.
    func listSections(identifier: (String) -> Data) -> [SyncDeletion] {
        DeletedSectionCacheEntity.listAll(on: context)
            .map {
                SyncDeletion(identifier: identifier($0.sectionID), deletedAt: $0.deletedAt, sectionID: $0.sectionID)
            }
            .sorted { $0.recordName < $1.recordName }
    }

    func sectionMetadata(sectionID: String) -> Data? {
        DeletedSectionCacheEntity.find(on: context, sectionID: sectionID).first?.metadata
    }

    func updateOrCreateSection(sectionID: String, deletedAt: Date, metadata: Data) {
        let entity = DeletedSectionCacheEntity.find(on: context, sectionID: sectionID).first
            ?? DeletedSectionCacheEntity.insert(into: context)
        entity.sectionID = sectionID
        entity.deletedAt = deletedAt
        entity.metadata = metadata
    }

    func deleteSection(sectionID: String) {
        DeletedSectionCacheEntity.find(on: context, sectionID: sectionID).forEach { context.delete($0) }
    }

    // MARK: -

    var isEmpty: Bool {
        DeletedServiceCacheEntity.listAll(on: context).isEmpty
            && DeletedSectionCacheEntity.listAll(on: context).isEmpty
    }

    func purge() {
        DeletedServiceCacheEntity.listAll(on: context).forEach { context.delete($0) }
        DeletedSectionCacheEntity.listAll(on: context).forEach { context.delete($0) }
        coreDataStack.save()
    }

    func save() {
        coreDataStack.save()
    }
}
