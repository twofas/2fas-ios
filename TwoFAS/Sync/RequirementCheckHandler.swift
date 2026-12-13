//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2025 Two Factor Authentication Service, Inc.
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
import CloudKit
import Common

final class RequirementCheckHandler {
    var newerVersion: (() -> Void)?
    var cloudEncrypted: ((Info.Encryption?) -> Void)?
    var encryptionError: ((EncryptionError) -> Void)?
    
    private let encryptionHandler: SyncEncryptionHandler
    private let infoHandler: InfoHandler
    
    init(encryptionHandler: SyncEncryptionHandler, infoHandler: InfoHandler) {
        self.encryptionHandler = encryptionHandler
        self.infoHandler = infoHandler
    }
}

extension RequirementCheckHandler: RequirementCheckHandling {
    func checkIfStopSync(using records: [CKRecord], migrationPending: Bool, encryptionPending: Bool) -> Bool {
        Log("RequirementCheckHandler - checkIfStopSync", module: .cloudSync)
        if let infoRecord = records.first(where: { RecordType(rawValue: $0.recordType) == .info }) {
            let info = InfoRecord(record: infoRecord)
            if info.version > Info.version {
                Log("RequirementCheckHandler - STOP: Never version!", module: .cloudSync)
                newerVersion?()
                return true
            }
            // The data of a vault that is migrated is read with the keys too – without them nothing would be read
            // and an empty vault would be written in its place. Only the oldest vaults had no encryption to check.
            let checksEncryption = !encryptionPending && (!migrationPending || info.version >= 3)
            Log(
                "RequirementCheckHandler - Info version \(info.version), encryption \"\(info.encryption)\", "
                + "this device: \"\(encryptionHandler.encryptionType.rawValue)\", migrating: \(migrationPending), "
                + "change of the key pending: \(encryptionPending), checking the keys: \(checksEncryption)",
                module: .cloudSync
            )
            if checksEncryption {
                if info.encryption.isEmpty {
                    Log("RequirementCheckHandler - the vault names no key, creating the keys", module: .cloudSync)
                    if !firstEncryptionRun() {
                        encryptionError?(.cantCreateEncryptionElements)
                        return true
                    }
                } else if lacksSystemKey(of: Info.Encryption(rawValue: info.encryption)) {
                    Log(
                        "RequirementCheckHandler - STOP: the vault uses the system key, this device has only a local "
                        + "stand-in",
                        module: .cloudSync
                    )
                    encryptionError?(.missingSystemKey)
                    return true
                } else {
                    if encryptionHandler.encryptionType.rawValue == info.encryption {
                        if !encryptionHandler.hasCompleteEncryptionElements {
                            Log(
                                "RequirementCheckHandler - STOP: keys are missing on this device (system "
                                + "elements: \(encryptionHandler.hasSystemEncryptionElements))",
                                module: .cloudSync
                            )
                            if encryptionHandler.encryptionType == .user {
                                if encryptionHandler.hasSystemEncryptionElements {
                                    encryptionError?(.missingUserKey)
                                } else {
                                    encryptionError?(.missingAllKeys)
                                }
                            } else {
                                encryptionError?(.missingSystemKey)
                            }
                            return true
                        }
                        
                        if let infoEncryptionReference = info.encryptionReference,
                           let infoDecryptedReference = encryptionHandler.decrypt(infoEncryptionReference),
                           let encryptionReference,
                           let decryptedReference = encryptionHandler.decrypt(encryptionReference) {
                            if infoDecryptedReference != decryptedReference {
                                Log(
                                    "RequirementCheckHandler - STOP: Different encryption reference!",
                                    module: .cloudSync
                                )
                                keysDoNotOpenVault(sealedWith: Info.Encryption(rawValue: info.encryption))
                                return true
                            }
                        } else { // if we have info.encryption then this path is set also - we shouldn't enter here ever
                            Log("RequirementCheckHandler - STOP: Different encryption reference!", module: .cloudSync)
                            keysDoNotOpenVault(sealedWith: Info.Encryption(rawValue: info.encryption))
                            return true
                        }
                    } else {
                        Log("RequirementCheckHandler - STOP: Different encryption type!", module: .cloudSync)
                        cloudEncrypted?(Info.Encryption(rawValue: info.encryption))
                        return true
                    }
                }
            }
        } else if infoHandler.metadata == nil, !migrationPending {
            // No Info record in what was fetched and none known from before: a clean cloud. A fetch without the
            // Info record is otherwise the usual case – it's there, only unchanged – and must never touch the keys.
            //
            // Not while a vault is migrated: the new vault is empty then too, but the keys are the ones the old
            // vault was read with. Starting it as a clean cloud would switch this device to the system key –
            // the password of the backup would be dropped without a word.
            Log("RequirementCheckHandler - no Info record fetched or cached: a clean cloud", module: .cloudSync)
            if !firstEncryptionRun() {
                encryptionError?(.cantCreateEncryptionElements)
                return true
            }
        } else {
            Log(
                "RequirementCheckHandler - no Info record in what was fetched, nothing to check (Info cached: "
                + "\(infoHandler.metadata != nil), migrating: \(migrationPending))",
                module: .cloudSync
            )
            if infoHandler.metadata != nil,
               !encryptionHandler.hasCompleteEncryptionElements || lacksSystemKey(of: infoHandler.encryptionType) {
                Log("RequirementCheckHandler - STOP: the keys of the known vault are missing", module: .cloudSync)
                encryptionError?(missingKeysOfKnownVault)
                return true
            }
        }
        Log("RequirementCheckHandler - everything is fine. Continuing ...", module: .cloudSync)
        return false
    }
    
    // First run on clean iCloud
    // Set encryption to .system and create the key
    private func firstEncryptionRun() -> Bool {
        switch encryptionHandler.create() {
        case .success:
            return true
        case .failure(let error):
            Log("RequirementCheckHandler - can't create the keys: \(error)", module: .cloudSync, severity: .error)
            return false
        }
    }
    
    private var encryptionReference: Data? {
        encryptionHandler.encryptionReference
    }
    
    private func lacksSystemKey(of encryption: Info.Encryption?) -> Bool {
        encryption == .system && encryptionHandler.usesLocalSystemKey
    }

    /// The vault and this device use the same kind of key, but not the same key. With a password it's asked for
    /// again. A system key can't be asked for: the one of the vault is missing here, as when there was none –
    /// it can be imported, or the backup erased.
    private func keysDoNotOpenVault(sealedWith encryption: Info.Encryption?) {
        if encryption == .system {
            encryptionError?(.missingSystemKey)
        } else {
            cloudEncrypted?(encryption)
        }
    }

    private var missingKeysOfKnownVault: EncryptionError {
        guard infoHandler.encryptionType == .user else { return .missingSystemKey }
        return encryptionHandler.hasSystemEncryptionElements ? .missingUserKey : .missingAllKeys
    }
}
