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
import KeychainAccess
import SignalArgon2
import CryptoKit
import Common

final class SyncEncryptionHandler {
    enum CreationError: Error {
        case cantCreateSalt
        case cantCreateSystemKey
        case missingUserKey
    }
    
    var keyDidChange: Callback?
    
    private let keychain: Keychain
    /// Never leaves this device – for the stand-in system key
    private let localKeychain: Keychain
    private let userDefaults: UserDefaults
    
    private let systemKeyKey = "io.twofas.systemKeyKey"
    private let localSystemKeyKey = "io.twofas.localSystemKeyKey"
    private let userKeyKey = "io.twofas.userKeyKey"
    private let usedKeyKey = "io.twofas.usedKeyKey"
    private let saltKey = "io.twofas.saltKey"
    private let kdfParametersKey = "io.twofas.kdfParametersKey"
    private let previousRecordKeyKey = "io.twofas.previousRecordKeyKey"
    private static let saltByteCount = 16
    
    private let reference: Data
    
    private var cachedSalt: Data?
    private var cachedSystemKey: SymmetricKey?
    /// `cachedSystemKey` is a stand-in made on this device because the real one – shared through the iCloud
    /// Keychain – wasn't there when the user's key was recovered with the password. It only seals what this
    /// device stores (the user's key, which key is used). It's never put into the iCloud Keychain, where it
    /// would compete with the real key on the other devices; when the real one arrives, it replaces it.
    private(set) var usesLocalSystemKey = false
    private var cachedUsedKey: Info.Encryption = .system
    private var cachedUserKey: SymmetricKey?
    private var cachedEncryptionReference: Data?
    
    /// What the Info record carried when it was last fetched
    private var cloudInfo = SyncCloudEncryptionInfo.empty
    private var cachedIdentifierKey: SyncIdentifierKey?
    /// The key the records were sealed with before the change of the key that is in progress (see
    /// `beginKeyChange()`)
    private var cachedPreviousRecordKey: SymmetricKey?
    
    /// - Parameter localEncryptionKeyData: Not used on the phone any more (the ticket for the watch is made with
    ///   a key of its own) – kept so that the handlers of the phone and the watch are created the same way.
    init(
        reference: Data,
        localEncryptionKeyData: Data,
        keychainService: String = Config.keychainSync,
        userDefaults: UserDefaults = .standard
    ) {
        self.reference = reference
        self.keychain = Keychain(service: keychainService)
            .synchronizable(true)
            .accessibility(.afterFirstUnlock)
        self.localKeychain = Keychain(service: keychainService)
            .synchronizable(false)
            .accessibility(.afterFirstUnlockThisDeviceOnly)
        self.userDefaults = userDefaults
    }
    
    func initialize() {
        if let savedSalt = keychain[data: saltKey] {
            cachedSalt = savedSalt
        }
        
        let localSystemKey = localKeychain[data: localSystemKeyKey].map { SymmetricKey(data: $0) }
        if let savedSystemKey = keychain[data: systemKeyKey] {
            let systemKey = SymmetricKey(data: savedSystemKey)
            if let localSystemKey {
                // The real key arrived – what the stand-in sealed is sealed with it from now on
                adoptSystemKey(systemKey, replacing: localSystemKey)
            } else {
                cachedSystemKey = systemKey
                usesLocalSystemKey = false
            }
        } else if let localSystemKey {
            cachedSystemKey = localSystemKey
            usesLocalSystemKey = true
        }
        
        if let usedKeyValue = usedKey() {
            if usedKeyValue == .user {
                if let userKeyValue = userKey() {
                    cachedUserKey = SymmetricKey(data: userKeyValue)
                }
            }
            cachedUsedKey = usedKeyValue
        }

        cachedEncryptionReference = encrypt(reference)
        cachedPreviousRecordKey = localKeychain[data: previousRecordKeyKey].map { SymmetricKey(data: $0) }
        logState("initialized")
    }
    
    /// Which keys this device has and uses – never the keys themselves
    private func logState(_ event: String) {
        Log(
            "SyncEncryptionHandler: \(event). Uses: \"\(cachedUsedKey.rawValue)\", salt: \(cachedSalt != nil), "
            + "system key: \(cachedSystemKey != nil) (local stand-in: \(usesLocalSystemKey)), key of the "
            + "password: \(cachedUserKey != nil), change of the key in progress: "
            + "\(cachedPreviousRecordKey != nil)",
            module: .cloudSync
        )
    }
    
    // MARK: - A change of the key in progress
    
    /// The records of the cloud are sealed again with another key in several operations. Until the last one is
    /// through, the cloud has records of both keys and an Info record that still names the old one. The old key
    /// is kept on this device – in its keychain, so it survives the app being closed – for as long: the records
    /// that weren't sealed again yet are read with it, and the change is finished by the next sync.
    var isKeyChangeInProgress: Bool { cachedPreviousRecordKey != nil }
    
    var previousRecordKey: SymmetricKey? { cachedPreviousRecordKey }
    
    /// Called right before the key is replaced (`setUserKey(_:)`, `setSystemKey()`)
    func beginKeyChange() {
        // A change on top of one that wasn't finished: the oldest key stays – it's the one the cloud names
        guard cachedPreviousRecordKey == nil, let currentKey else {
            Log(
                "SyncEncryptionHandler: a change of the key begins – the previous key isn't saved again "
                + "(one is kept already: \(cachedPreviousRecordKey != nil))",
                module: .cloudSync
            )
            return
        }
        Log("SyncEncryptionHandler: a change of the key begins, the previous key is kept", module: .cloudSync)
        localKeychain[data: previousRecordKeyKey] = currentKey.withUnsafeBytes { Data($0) }
        cachedPreviousRecordKey = currentKey
    }
    
    /// Every record and the Info record are sealed with the current key – or the change was given up with the
    /// backup (turned off, erased)
    func finishKeyChange() {
        if cachedPreviousRecordKey != nil {
            Log("SyncEncryptionHandler: the change of the key is over, the previous key is dropped", module: .cloudSync)
        }
        localKeychain[data: previousRecordKeyKey] = nil
        cachedPreviousRecordKey = nil
    }
    
    /// Makes sure there is a salt and a system key, and uses the system key. What exists is never replaced: both
    /// are shared by all devices of the user through the iCloud Keychain, and everything in the cloud that was
    /// sealed with them would be lost with them.
    func create() -> Result<Void, CreationError> {
        if cachedSalt == nil {
            guard let createdSalt = createSalt() else {
                Log("SyncEncryptionHandler: Can't create salt!", module: .cloudSync, severity: .error)
                return .failure(.cantCreateSalt)
            }
            keychain[data: saltKey] = createdSalt
            cachedSalt = createdSalt
        }
        
        if cachedSystemKey == nil || usesLocalSystemKey {
            // A stand-in key can't be the key of the cloud – the other devices don't have it
            guard let keyData = Self.randomKeyData() else {
                Log("SyncEncryptionHandler: Can't create system key!", module: .cloudSync, severity: .error)
                return .failure(.cantCreateSystemKey)
            }
            keychain[data: systemKeyKey] = keyData
            let systemKey = SymmetricKey(data: keyData)
            if usesLocalSystemKey, let localSystemKey = cachedSystemKey {
                adoptSystemKey(systemKey, replacing: localSystemKey)
            } else {
                cachedSystemKey = systemKey
            }
        }
        
        cachedUsedKey = .system
        setUsedKey(.system)
        
        cachedEncryptionReference = encrypt(reference)
        logState("keys made sure of for a clean cloud")
        
        return .success(())
    }
    
    /// Seals what `oldKey` sealed on this device (the user's key, which key is used) with `systemKey` and
    /// forgets the stand-in key.
    private func adoptSystemKey(_ systemKey: SymmetricKey, replacing oldKey: SymmetricKey) {
        cachedSystemKey = oldKey
        let storedUserKey = userKey()
        let storedUsedKey = usedKey()
        cachedSystemKey = systemKey
        usesLocalSystemKey = false
        if let storedUserKey {
            saveUserKey(storedUserKey)
        }
        if let storedUsedKey {
            setUsedKey(storedUsedKey)
        }
        localKeychain[data: localSystemKeyKey] = nil
        Log("SyncEncryptionHandler: the system key replaced the local stand-in", module: .cloudSync)
    }
    
    /// The keychain is read when the app starts. The iCloud Keychain may deliver the system key later, while the
    /// app runs: a device that has none, or only a stand-in, takes it then. Not to be called during a sync.
    /// - Returns: Whether the system key arrived and is in use now.
    @discardableResult
    func adoptDeliveredSystemKey() -> Bool {
        guard cachedSystemKey == nil || usesLocalSystemKey,
              let savedSystemKey = keychain[data: systemKeyKey] else { return false }
        // The salt comes with the key
        if let savedSalt = keychain[data: saltKey] {
            cachedSalt = savedSalt
        }
        let systemKey = SymmetricKey(data: savedSystemKey)
        if usesLocalSystemKey, let localSystemKey = cachedSystemKey {
            adoptSystemKey(systemKey, replacing: localSystemKey)
        } else {
            cachedSystemKey = systemKey
            usesLocalSystemKey = false
        }
        // Opened again with the keys there are now
        cachedIdentifierKey = nil
        cachedEncryptionReference = encrypt(reference)
        logState("the system key arrived while the app was running")
        return true
    }
    
    /// - Returns: `false` when there is no stand-in, or it couldn't be put into the iCloud Keychain – it stays the
    ///   stand-in of this device then, and nothing is removed.
    @discardableResult
    func promoteLocalSystemKey() -> Bool {
        guard usesLocalSystemKey, let cachedSystemKey else { return false }
        let keyData = cachedSystemKey.withUnsafeBytes { Data($0) }
        keychain[data: systemKeyKey] = keyData
        // The write reports nothing. Read back before the only other copy is removed: a key that didn't get
        // there would be gone with the next start of the app – and with it everything sealed with it.
        guard keychain[data: systemKeyKey] == keyData else {
            Log(
                "SyncEncryptionHandler: the local stand-in couldn't be saved as the system key. Kept as it was",
                module: .cloudSync,
                severity: .error
            )
            return false
        }
        localKeychain[data: localSystemKeyKey] = nil
        usesLocalSystemKey = false
        Log("SyncEncryptionHandler: the local stand-in became the system key", module: .cloudSync)
        return true
    }
    
    private static func randomKeyData() -> Data? {
        var keyData = Data(count: 32)
        let result = keyData.withUnsafeMutableBytes {
            SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!)
        }
        return result == errSecSuccess ? keyData : nil
    }
    
    /// Brings back the user's key on a device that doesn't have it, from the password: the key is derived with
    /// the salt and the parameters the Info record carries and checked against the encryption reference of the
    /// cloud. Nothing changes when the password is wrong.
    ///
    /// On a device that has no system key either (no iCloud Keychain) a local one is created – the user's key is
    /// kept sealed with it.
    /// - Parameter cloudReference: The encryption reference of the Info record.
    /// - Returns: Whether the password opened the reference and the key is in use now.
    func recoverUserKey(password: String, cloudReference: Data?) -> Bool {
        guard let cloudReference else {
            Log("SyncEncryptionHandler: No reference to check the password with", module: .cloudSync, severity: .error)
            return false
        }
        let recovered = deriveUserKey(
            password: password,
            cloudReference: cloudReference,
            candidates: recoveryCandidates()
        )
        return applyRecoveredUserKey(recovered)
    }
    
    /// `recoverUserKey(password:cloudReference:)` with the key derived off the calling thread – deriving takes
    /// a noticeable moment, and several salts and parameters may have to be tried. Has to be called on the main
    /// thread; `completion` is called there too.
    func recoverUserKey(password: String, cloudReference: Data?, completion: @escaping (Bool) -> Void) {
        guard let cloudReference else {
            Log("SyncEncryptionHandler: No reference to check the password with", module: .cloudSync, severity: .error)
            completion(false)
            return
        }
        // Read here – deriving touches nothing of the handler that can change
        let candidates = recoveryCandidates()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let recovered = self?.deriveUserKey(
                password: password,
                cloudReference: cloudReference,
                candidates: candidates
            )
            DispatchQueue.main.async {
                completion(self?.applyRecoveredUserKey(recovered) ?? false)
            }
        }
    }
    
    private struct RecoveryCandidate: Equatable {
        let salt: Data
        let parameters: SyncKDFParameters
    }
    
    private struct RecoveredUserKey {
        let key: Data
        let salt: Data
        let parameters: SyncKDFParameters
    }
    
    /// What the key of the cloud may have been derived with. What the cloud says comes first: the salt or the
    /// parameters kept on this device may be those of another key.
    private func recoveryCandidates() -> [RecoveryCandidate] {
        let salts = [cloudInfo.kdfSalt, cachedSalt.map { Data($0.prefix(Self.saltByteCount)) }]
            .compactMap { $0 }
            .filter { $0.count == Self.saltByteCount }
        var candidates: [RecoveryCandidate] = []
        for salt in salts {
            for parameters in candidateKDFParameters {
                candidates.append(RecoveryCandidate(salt: salt, parameters: parameters))
            }
        }
        return candidates.reduce(into: []) { unique, candidate in
            if !unique.contains(candidate) {
                unique.append(candidate)
            }
        }
    }
    
    /// What a user's key that isn't on this device may have been derived with, the most likely first: what the
    /// cloud says, what was saved here with the last key, what was used before the parameters were stored.
    /// The same for recovering the key with the password and for importing it from a file.
    private var candidateKDFParameters: [SyncKDFParameters] {
        let cloudParameters = cloudInfo.kdfParameters
            .flatMap { SyncKDFParameters(encoded: $0) }
            .flatMap { $0.isSupported ? $0 : nil }
        return [cloudParameters, userKeyParameters, .legacy].compactMap { $0 }.reduce(into: []) { unique, parameters in
            if !unique.contains(parameters) {
                unique.append(parameters)
            }
        }
    }
    
    /// The first candidate whose key opens the encryption reference of the cloud. Reads nothing of the handler
    /// that changes – can run off the main thread.
    private func deriveUserKey(
        password: String,
        cloudReference: Data,
        candidates: [RecoveryCandidate]
    ) -> RecoveredUserKey? {
        for candidate in candidates {
            guard let key = generateKey(for: password, parameters: candidate.parameters, salt: candidate.salt),
                  decrypt(cloudReference, using: SymmetricKey(data: key)) == reference else { continue }
            return RecoveredUserKey(key: key, salt: candidate.salt, parameters: candidate.parameters)
        }
        return nil
    }
    
    private func applyRecoveredUserKey(_ recovered: RecoveredUserKey?) -> Bool {
        guard let recovered else {
            Log("SyncEncryptionHandler: The password doesn't open the cloud", module: .cloudSync)
            return false
        }
        Log(
            "SyncEncryptionHandler: the password opens the cloud. Salt of this device: "
            + "\(cachedSalt.map { Data($0.prefix(Self.saltByteCount)) } == recovered.salt), system key here: "
            + "\(cachedSystemKey != nil)",
            module: .cloudSync
        )
        if cachedSystemKey == nil {
            // The real system key isn't here (the iCloud Keychain is off, or it didn't deliver it yet). A
            // stand-in that stays on this device seals the user's key; a new key put into the iCloud Keychain
            // could replace the real one on the other devices.
            guard let keyData = Self.randomKeyData() else { return false }
            localKeychain[data: localSystemKeyKey] = keyData
            cachedSystemKey = SymmetricKey(data: keyData)
            usesLocalSystemKey = true
        }
        if cachedSalt.map({ Data($0.prefix(Self.saltByteCount)) }) != recovered.salt {
            // The salt of the cloud – this device derives the same key from now on
            keychain[data: saltKey] = recovered.salt
            cachedSalt = recovered.salt
        }
        saveUserKeyParameters(recovered.parameters)
        saveUserKey(recovered.key)
        cachedUserKey = SymmetricKey(data: recovered.key)
        setUsedKey(.user)
        cachedUsedKey = .user
        cachedIdentifierKey = nil
        cachedEncryptionReference = encrypt(reference)
        return true
    }
    
    func exportKeys() -> (salt: Data, systemKey: Data)? {
        guard let salt = keychain[data: saltKey], let systemKey = keychain[data: systemKeyKey]  else {
            Log(
                "SyncEncryptionHandler: Cannot export keys – salt or system key missing",
                module: .cloudSync,
                severity: .error
            )
            return nil
        }
        return (salt, systemKey)
    }
    
    /// Takes the salt and the system key from an exported file. Nothing is written before the keys are checked
    /// against the cloud, where that's possible: they replace what every device of the user has in the iCloud
    /// Keychain.
    /// - Parameters:
    ///   - cloudReference: The encryption reference of the Info record, `nil` when the cloud wasn't read yet.
    ///   - cloudEncryption: The key the cloud is sealed with, `nil` when the cloud wasn't read yet.
    @discardableResult
    func importKeys(
        salt: Data,
        systemKey: Data,
        cloudReference: Data? = nil,
        cloudEncryption: Info.Encryption? = nil
    ) -> CloudKeysImportResult {
        Log(
            "SyncEncryptionHandler: importing keys. Reference of the cloud known: \(cloudReference != nil), the "
            + "cloud names the key: \(cloudEncryption?.rawValue ?? "unknown")",
            module: .cloudSync
        )
        guard systemKey.count == 32, salt.count >= Self.saltByteCount else {
            Log("SyncEncryptionHandler: imported keys have unexpected sizes", module: .cloudSync, severity: .error)
            return .invalidKeys
        }
        let importedSystemKey = SymmetricKey(data: systemKey)
        if let cloudReference, cloudEncryption == .system {
            guard decrypt(cloudReference, using: importedSystemKey) == reference else {
                Log(
                    "SyncEncryptionHandler: import refused – the system key of the file doesn't open the cloud",
                    module: .cloudSync,
                    severity: .error
                )
                return .doesNotOpenBackup
            }
        }
        
        let previousSystemKey = cachedSystemKey
        let hadLocalSystemKey = usesLocalSystemKey
        keychain[data: saltKey] = salt
        cachedSalt = salt
        keychain[data: systemKeyKey] = systemKey
        if hadLocalSystemKey, let previousSystemKey {
            adoptSystemKey(importedSystemKey, replacing: previousSystemKey)
        } else {
            cachedSystemKey = importedSystemKey
            usesLocalSystemKey = false
        }
        
        if cloudEncryption == .system || usedKey() == nil {
            setUsedKey(.system)
        }
        cachedIdentifierKey = nil
        initialize()
        if cachedUsedKey == .user {
            keyDidChange?()
        }
        logState("keys imported")
        return .imported
    }
    
    /// DEBUG – the loss of the keys: this device forgets every key of the sync, and nothing is created in their
    /// place. What is left is what a device restored from a backup has: the data of the app, with what it cached
    /// of the cloud, and no key to open it with. The next sync stops on the missing keys.
    ///
    /// The salt and the system key are removed from the iCloud Keychain – the other devices of the account lose
    /// them too.
    func debugReloadAllKeys() {
        removeSystemEncryptionElements()
        userDefaults.removeObject(forKey: userKeyKey)
        userDefaults.removeObject(forKey: usedKeyKey)
        userDefaults.removeObject(forKey: kdfParametersKey)
        userDefaults.synchronize()
        cachedUserKey = nil
        cachedUsedKey = .system
        cachedEncryptionReference = nil
        // Opened earlier with a key that is gone – not opened again without it
        cachedIdentifierKey = nil
        finishKeyChange()
        logState("DEBUG - all keys were forgotten")
    }
    
    /// Forgets the salt and the system key – `create()` never replaces the ones that exist
    func removeSystemEncryptionElements() {
        keychain[data: saltKey] = nil
        keychain[data: systemKeyKey] = nil
        localKeychain[data: localSystemKeyKey] = nil
        cachedSalt = nil
        cachedSystemKey = nil
        usesLocalSystemKey = false
    }
}

extension SyncEncryptionHandler: SyncEncryptionHandling {
    var hasCompleteEncryptionElements: Bool {
        if usedKey() == .user {
            hasSystemEncryptionElements && userKey() != nil
        } else {
            hasSystemEncryptionElements
        }
    }
    
    var hasSystemEncryptionElements: Bool {
        cachedSalt != nil && cachedSystemKey != nil
    }
    
    func verifyUserPassword(_ password: String) -> Bool {
        guard canVerifyUserPassword else { return false }
        return isUserKeyValid(generateKey(for: password))
    }
    
    /// `verifyUserPassword(_:)` with the key derived off the calling thread. Has to be called on the main thread;
    /// `completion` is called there too.
    func verifyUserPassword(_ password: String, completion: @escaping (Bool) -> Void) {
        guard canVerifyUserPassword else {
            completion(false)
            return
        }
        deriveUserKey(for: password) { [weak self] key in
            completion(self?.isUserKeyValid(key) ?? false)
        }
    }
    
    /// The key of `password`, derived off the calling thread – deriving takes a noticeable moment. Has to be
    /// called on the main thread; `completion` is called there too, with `nil` when the key can't be derived.
    /// - Parameter parameters: `nil` – what the current user's key was derived with (to derive the same key).
    func deriveUserKey(
        for password: String,
        parameters: SyncKDFParameters? = nil,
        completion: @escaping (Data?) -> Void
    ) {
        // Read here – deriving touches nothing of the handler
        let parameters = parameters ?? userKeyParameters
        let salt = kdfSalt
        DispatchQueue.global(qos: .userInitiated).async {
            let key = Self.deriveKey(for: password, parameters: parameters, salt: salt)
            DispatchQueue.main.async {
                completion(key)
            }
        }
    }
    
    private var canVerifyUserPassword: Bool {
        guard usedKey() == .user else {
            Log(
                "SyncEncryptionHandler: Using system encryption - can't verify password",
                module: .cloudSync,
                severity: .error
            )
            return false
        }
        guard cachedEncryptionReference != nil else {
            Log(
                "SyncEncryptionHandler: No cached encryption reference",
                module: .cloudSync,
                severity: .error
            )
            return false
        }
        return true
    }
    
    /// Whether `key` opens the current encryption reference
    private func isUserKeyValid(_ key: Data?) -> Bool {
        guard let cachedEncryptionReference else { return false }
        guard let key else {
            Log("SyncEncryptionHandler: Can't recreate user key for verification", module: .cloudSync, severity: .error)
            return false
        }
        guard let data = decrypt(cachedEncryptionReference, using: SymmetricKey(data: key)) else {
            Log("SyncEncryptionHandler: Can't decrypt reference for verification", module: .cloudSync)
            return false
        }
        return data == reference
    }
    
    func setUserPassword(_ password: String) {
        // A new key never gets weaker parameters than the current ones, whatever the old key was derived with
        guard let key = generateKey(for: password, parameters: .current) else {
            Log("SyncEncryptionHandler: Can't create user key!", module: .cloudSync, severity: .error)
            return
        }
        setUserKey(key)
    }
    
    /// Touches nothing of the handler – can be called on any thread
    static func deriveKey(for password: String, parameters: SyncKDFParameters, salt: Data?) -> Data? {
        guard parameters.isSupported else {
            Log("SyncEncryptionHandler: Unsupported key derivation parameters", module: .cloudSync, severity: .error)
            return nil
        }
        guard let hexPassword = normalizeStringIntoHEXData(password) else {
            Log("SyncEncryptionHandler: Can't create HEX from Password", module: .cloudSync, severity: .error)
            return nil
        }
        
        guard let passwordData = Data(hexString: hexPassword) else {
            Log("SyncEncryptionHandler: Can't create HEX from Key", module: .cloudSync, severity: .error)
            return nil
        }
        guard let partOfSalt = salt else {
            Log("SyncEncryptionHandler: Cant' get salt!", module: .cloudSync, severity: .error)
            return nil
        }
        do {
            let (rawHash, _) = try Argon2.hash(
                iterations: UInt32(parameters.iterations),
                memoryInKiB: UInt32(parameters.memoryKiB),
                threads: UInt32(parameters.parallelism),
                password: passwordData,
                salt: partOfSalt,
                desiredLength: parameters.keyLength,
                variant: .id,
                version: .v13
            )
            return rawHash
        } catch {
            Log("SyncEncryptionHandler: Can't create key, error: \(error)", module: .cloudSync, severity: .error)
        }
        return nil
    }
    
    private static func normalizeStringIntoHEXData(_ string: String) -> String? {
        let normalized = string.decomposedStringWithCompatibilityMapping
        return normalized.data(using: .utf8)?
            .hexEncodedString()
    }
    
    /// What `setUserPassword(_:)` does with the key of the password, derived with the current parameters
    /// (`SyncKDFParameters.current`)
    func setUserKey(_ key: Data) {
        // Opened with the key that is replaced now – the identifiers of the records stay the same
        _ = identifierKey
        saveUserKeyParameters(.current)
        saveUserKey(key)
        cachedUserKey = SymmetricKey(data: key)
        
        setUsedKey(.user)
        cachedUsedKey = .user
        
        cachedEncryptionReference = encrypt(reference)
        logState("the key of a password was set")
        keyDidChange?()
    }
    
    /// - Returns: `false` when the stand-in had to become the system key and couldn't – nothing was changed.
    @discardableResult
    func setSystemKey(promotingLocalSystemKey: Bool = false) -> Bool {
        // Opened with the key that is replaced now – the identifiers of the records stay the same
        _ = identifierKey
        if promotingLocalSystemKey, usesLocalSystemKey, !promoteLocalSystemKey() {
            // The cloud would be sealed with a key no other device can get
            return false
        }
        saveUserKey(nil)
        saveUserKeyParameters(nil)
        cachedUserKey = nil
        
        setUsedKey(.system)
        cachedUsedKey = .system
        
        cachedEncryptionReference = encrypt(reference)
        logState("switched to the system key")
        keyDidChange?()
        return true
    }
    
    func encrypt(_ data: Data) -> Data? {
        guard let currentKey else {
            Log("Error while encrypting: no current key!", module: .cloudSync, severity: .error)
            return nil
        }
        guard let encrypted = encrypt(data, using: currentKey) else {
            return nil
        }
        return encrypted
    }
    
    func decrypt(_ data: Data) -> Data? {
        guard let currentKey else {
            Log("Error while decrypting: no current key!", module: .cloudSync, severity: .error)
            return nil
        }
        
        return decrypt(data, using: currentKey)
    }
    
    var encryptionReference: Data? {
        cachedEncryptionReference
    }
    
    var encryptionType: Info.Encryption {
        cachedUsedKey
    }
    
    /// The user's key for the paired watch `deviceCode`, sealed with the system key – the watch has that one from
    /// the iCloud Keychain, and nobody who only sees the Info record does. `nil` when the user's key isn't used.
    func watchTicket(for deviceCode: DeviceCode) -> Data? {
        // A ticket sealed with a stand-in key couldn't be opened by the watch – it has the real one
        guard !usesLocalSystemKey, usedKey() == .user, let userKey = userKey(), let cachedSystemKey else {
            return nil
        }
        do {
            return try SyncWatchTicket.seal(userKey: userKey, systemKey: cachedSystemKey, deviceCode: deviceCode.code)
        } catch {
            Log("SyncEncryptionHandler: Can't seal the watch ticket", module: .cloudSync, severity: .error)
            return nil
        }
    }
    
    // MARK: - Encryption info of the Info record
    
    var recordKey: SymmetricKey? { currentKey }
    
    var identifierKey: SyncIdentifierKey? {
        if let cachedIdentifierKey {
            return cachedIdentifierKey
        }
        guard let wrapped = cloudInfo.wrappedIdentifierKey, let currentKey else { return nil }
        // While the key is changed the Info record still carries it sealed with the previous one
        for key in [currentKey, cachedPreviousRecordKey].compactMap({ $0 }) {
            if let identifierKey = try? SyncIdentifierKey.unwrap(wrapped, with: key) {
                cachedIdentifierKey = identifierKey
                return identifierKey
            }
        }
        Log("SyncEncryptionHandler: Can't open the identifier key", module: .cloudSync, severity: .error)
        return nil
    }
    
    /// Creates the key of the record identifiers when the cloud has none – for a clean cloud or one that is
    /// migrated to the format that uses it. An existing key is never replaced: the names of all records depend on
    /// it.
    /// - Returns: Whether there is a key now.
    @discardableResult
    func createIdentifierKeyIfNeeded() -> Bool {
        if identifierKey != nil { return true }
        guard cloudInfo.wrappedIdentifierKey == nil, currentKey != nil else { return false }
        cachedIdentifierKey = .generate()
        return true
    }
    
    func cloudEncryptionInfo(cached: SyncCloudEncryptionInfo) -> SyncCloudEncryptionInfo {
        var info = cached
        if let salt = kdfSalt {
            info.kdfSalt = salt
        }
        if cachedUsedKey == .user {
            info.kdfParameters = userKeyParameters.encoded() ?? cached.kdfParameters
        }
        if let identifierKey, let currentKey, let wrapped = try? identifierKey.wrapped(with: currentKey) {
            info.wrappedIdentifierKey = wrapped
        }
        return info
    }
    
    func cloudEncryptionInfoFetched(_ info: SyncCloudEncryptionInfo) {
        if info.wrappedIdentifierKey != cloudInfo.wrappedIdentifierKey {
            // Sealed again (the password changed elsewhere) or another key (the cloud was erased)
            cachedIdentifierKey = nil
        }
        cloudInfo = info
    }
    
    func purge() {
        Log("SyncEncryptionHandler: purging the key of the password", module: .cloudSync)
        // The backup is given up, and with it a change of the key that wasn't finished
        finishKeyChange()
        saveUserKey(nil)
        if encryptionType == .user {
            setSystemKey()
        }
    }
}

private extension SyncEncryptionHandler {
    func encrypt(_ data: Data, using key: SymmetricKey) -> Data? {
        do {
            let sealedBox = try AES.GCM.seal(data, using: key)
            return sealedBox.combined
        } catch {
            Log("Error while encrypting: \(error)", module: .cloudSync, severity: .error)
            return nil
        }
    }
    
    func decrypt(_ data: Data, using key: SymmetricKey) -> Data? {
        do {
            let sealedBox = try AES.GCM.SealedBox(combined: data)
            let result = try AES.GCM.open(sealedBox, using: key)
            return result
        } catch {
            Log("Error while decrypting: \(error)", module: .cloudSync, severity: .error)
            return nil
        }
    }
    
    var currentKey: SymmetricKey? {
        if cachedUsedKey == .system {
            cachedSystemKey
        } else {
            cachedUserKey
        }
    }
    
    /// The salt the user's key is derived with: this device's (from the iCloud Keychain) or, on a device that
    /// doesn't have it, the one the Info record carries
    var kdfSalt: Data? {
        if let cachedSalt, cachedSalt.count >= Self.saltByteCount {
            return Data(cachedSalt.prefix(Self.saltByteCount))
        }
        guard let salt = cloudInfo.kdfSalt, salt.count == Self.saltByteCount else { return nil }
        return salt
    }
    
    /// What the current user's key was derived with: saved when the key was set here, otherwise what the Info
    /// record says, otherwise what was used before the parameters were stored
    var userKeyParameters: SyncKDFParameters {
        if let encoded = userDefaults.data(forKey: kdfParametersKey),
           let parameters = SyncKDFParameters(encoded: encoded), parameters.isSupported {
            return parameters
        }
        if let encoded = cloudInfo.kdfParameters,
           let parameters = SyncKDFParameters(encoded: encoded), parameters.isSupported {
            return parameters
        }
        return .legacy
    }
    
    private func saveUserKeyParameters(_ parameters: SyncKDFParameters?) {
        userDefaults.set(parameters?.encoded(), forKey: kdfParametersKey)
        userDefaults.synchronize()
    }
    
    /// - Parameter parameters: `nil` – what the current user's key was derived with (to derive the same key).
    /// - Parameter salt: `nil` – the salt of the current user's key.
    func generateKey(for password: String, parameters: SyncKDFParameters? = nil, salt: Data? = nil) -> Data? {
        Self.deriveKey(for: password, parameters: parameters ?? userKeyParameters, salt: salt ?? kdfSalt)
    }
    
    private func createSalt() -> Data? {
        let str = String.random(length: 64)
        guard let data = str.data(using: .utf8) else {
            Log("Can't create data for salt", module: .cloudSync, severity: .error)
            return nil
        }
        return Data(SHA256.hash(data: data))
    }
    
    private func saveUserKey(_ userKey: Data?) {
        guard let userKey else {
            userDefaults.set(nil, forKey: userKeyKey)
            userDefaults.synchronize()
            return
        }
        guard let cachedSystemKey, let encrypted = encrypt(userKey, using: cachedSystemKey) else {
            Log("Can't encrypt user key for saving", module: .cloudSync, severity: .error)
            return
        }
        userDefaults.set(encrypted, forKey: userKeyKey)
        userDefaults.synchronize()
    }
    
    private func userKey() -> Data? {
        guard let encrypted = userDefaults.data(forKey: userKeyKey) else {
            return nil
        }
        guard let cachedSystemKey, let decrypted = decrypt(encrypted, using: cachedSystemKey) else {
            Log("Can't decrypt user key for retrieval", module: .cloudSync, severity: .error)
            return nil
        }
        return decrypted
    }
    
    private func setUsedKey(_ usedKey: Info.Encryption) {
        guard let cachedSystemKey,
              let data = usedKey.rawValue.data(using: .utf8),
              let encrypted = encrypt(data, using: cachedSystemKey) else {
            Log("Can't encrypt used key for saving", module: .cloudSync, severity: .error)
            return
        }
        userDefaults.set(encrypted, forKey: usedKeyKey)
        userDefaults.synchronize()
    }
    
    private func usedKey() -> Info.Encryption? {
        guard let encrypted = userDefaults.data(forKey: usedKeyKey) else {
            return nil
        }
        guard let cachedSystemKey,
              let decryptedData = decrypt(encrypted, using: cachedSystemKey),
              let decryptedRaw = String(data: decryptedData, encoding: .utf8),
              let decrypted = Info.Encryption(rawValue: decryptedRaw)
        else {
            Log("Can't decrypt used key for retrieval", module: .cloudSync, severity: .error)
            return nil
        }
        return decrypted
    }
}

public struct ExchangeKDFParameters: Codable, Equatable {
    public static let argon2id = "argon2id"
    public static let argon2Version13 = 0x13

    public var algorithm: String
    public var version: Int
    public var iterations: Int
    public var memoryKiB: Int
    public var parallelism: Int
    public var keyLength: Int

    public static let current = ExchangeKDFParameters(
        algorithm: argon2id,
        version: argon2Version13,
        iterations: 3,
        memoryKiB: 64 * 1024,
        parallelism: 4,
        keyLength: 32
    )

    public var isSupported: Bool {
        algorithm.lowercased() == Self.argon2id
            && version == Self.argon2Version13
            && (1...64).contains(iterations)
            && (8 * 1024...1024 * 1024).contains(memoryKiB)
            && (1...16).contains(parallelism)
            && keyLength == 32
    }

    public init(algorithm: String, version: Int, iterations: Int, memoryKiB: Int, parallelism: Int, keyLength: Int) {
        self.algorithm = algorithm
        self.version = version
        self.iterations = iterations
        self.memoryKiB = memoryKiB
        self.parallelism = parallelism
        self.keyLength = keyLength
    }
}

public enum ExchangeFileKeyDerivation {
    public static let saltLength = 16

    public static func deriveKey(for password: String, parameters: ExchangeKDFParameters, salt: Data) -> SymmetricKey? {
        guard parameters.isSupported else {
            Log(
                "ExchangeFileKeyDerivation: Unsupported key derivation parameters",
                module: .protection,
                severity: .error
            )
            return nil
        }
        let passwordData = Data(password.decomposedStringWithCompatibilityMapping.utf8)
        do {
            let (rawHash, _) = try Argon2.hash(
                iterations: UInt32(parameters.iterations),
                memoryInKiB: UInt32(parameters.memoryKiB),
                threads: UInt32(parameters.parallelism),
                password: passwordData,
                salt: salt,
                desiredLength: parameters.keyLength,
                variant: .id,
                version: .v13
            )
            return SymmetricKey(data: rawHash)
        } catch {
            Log("ExchangeFileKeyDerivation: Can't create key, error: \(error)", module: .protection, severity: .error)
        }
        return nil
    }
}

/// Encryption of the 2FAS file, schema version 5: AES-256-GCM over the whole data tree, bound to the schema version
public enum ExchangeFileV5Cipher {
    public static let nonceLength = 12
    public static let tagLength = 16

    public static func associatedData(schemaVersion: Int) -> Data {
        Data("2fas.exchange.v\(schemaVersion)".utf8)
    }

    public static func randomBytes(count: Int) -> Data {
        var generator = SystemRandomNumberGenerator()
        return Data((0..<count).map { _ in UInt8.random(in: .min ... .max, using: &generator) })
    }

    /// - Returns: ciphertext followed by the tag
    public static func seal(_ plaintext: Data, key: SymmetricKey, nonce: Data, schemaVersion: Int) -> Data? {
        guard nonce.count == nonceLength, let nonce = try? AES.GCM.Nonce(data: nonce) else { return nil }
        do {
            let box = try AES.GCM.seal(
                plaintext,
                using: key,
                nonce: nonce,
                authenticating: associatedData(schemaVersion: schemaVersion)
            )
            return box.ciphertext + box.tag
        } catch {
            Log("ExchangeFileV5Cipher: Can't encrypt, error: \(error)", module: .protection, severity: .error)
            return nil
        }
    }

    /// - Returns: `nil` when the key is wrong or the data was changed
    public static func open(_ sealed: Data, key: SymmetricKey, nonce: Data, schemaVersion: Int) -> Data? {
        guard nonce.count == nonceLength, sealed.count >= tagLength,
              let nonce = try? AES.GCM.Nonce(data: nonce),
              let box = try? AES.GCM.SealedBox(
                nonce: nonce,
                ciphertext: sealed.dropLast(tagLength),
                tag: sealed.suffix(tagLength)
              )
        else { return nil }
        return try? AES.GCM.open(box, using: key, authenticating: associatedData(schemaVersion: schemaVersion))
    }
}
