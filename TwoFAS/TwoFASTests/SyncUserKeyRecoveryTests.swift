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

import XCTest
import CryptoKit
import CloudKit
@testable import Common
@testable import Protection
@testable import Sync

// MARK: - Recovering the user's key with the password

final class SyncUserKeyRecoveryTests: XCTestCase {
    private let reference = Data("reference".utf8)
    private var suites: [String] = []
    private var devices: [SyncEncryptionHandler] = []

    override func setUp() {
        super.setUp()
        suites = []
        devices = []
    }

    override func tearDown() {
        suites.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        devices.forEach { $0.removeSystemEncryptionElements() }
        suites = []
        devices = []
        super.tearDown()
    }

    /// A device of its own: a keychain and defaults nothing else uses
    private func makeDevice() -> SyncEncryptionHandler {
        makeDevice(named: "SyncUserKeyRecoveryTests.\(UUID().uuidString)")
    }

    /// - Parameter name: The same name again is the same device after the app was started again.
    private func makeDevice(named name: String) -> SyncEncryptionHandler {
        suites.append(name)
        let handler = SyncEncryptionHandler(
            reference: reference,
            localEncryptionKeyData: Data(count: 32),
            keychainService: name,
            userDefaults: UserDefaults(suiteName: name)! // swiftlint:disable:this force_unwrapping
        )
        handler.initialize()
        devices.append(handler)
        return handler
    }

    /// A device that protects the cloud with `password`, and what it leaves in the Info record
    private func makeProtectedCloud(password: String) throws -> (info: SyncCloudEncryptionInfo, reference: Data) {
        let device = makeDevice()
        guard case .success = device.create() else {
            throw XCTSkip("The keychain isn't available in this run")
        }
        guard device.hasSystemEncryptionElements else {
            throw XCTSkip("The keychain isn't available in this run")
        }
        device.setUserPassword(password)
        let info = device.cloudEncryptionInfo(cached: .empty)
        return (info, try XCTUnwrap(device.encryptionReference))
    }

    func testPasswordBringsBackTheKeyOnADeviceWithoutAnyKeys() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        XCTAssertNotNil(cloud.info.kdfSalt)
        XCTAssertNotNil(cloud.info.kdfParameters)

        let device = makeDevice()
        XCTAssertFalse(device.hasSystemEncryptionElements)
        device.cloudEncryptionInfoFetched(cloud.info)

        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))
        XCTAssertEqual(device.encryptionType, .user)
        XCTAssertTrue(device.hasCompleteEncryptionElements)
        // The same key: what one device seals, the other opens
        XCTAssertEqual(device.decrypt(cloud.reference), reference)
        XCTAssertTrue(device.verifyUserPassword("correct horse"))
    }

    /// The iCloud Keychain delivers the system key while the app is running: the device takes it without being
    /// started again, and opens what the other device sealed
    func testSystemKeyDeliveredWhileTheAppRunsIsTakenOver() throws {
        let name = "SyncUserKeyRecoveryTests.\(UUID().uuidString)"
        let waiting = makeDevice(named: name)
        XCTAssertFalse(waiting.hasSystemEncryptionElements)
        XCTAssertFalse(waiting.adoptDeliveredSystemKey(), "Nothing was delivered yet")

        // Another device of the account – the same keychain – creates the keys
        let other = makeDevice(named: name)
        guard case .success = other.create(), other.hasSystemEncryptionElements else {
            throw XCTSkip("The keychain isn't available in this run")
        }
        let sealed = try XCTUnwrap(other.encryptionReference)
        XCTAssertFalse(waiting.hasSystemEncryptionElements, "The keychain is read only when asked")

        XCTAssertTrue(waiting.adoptDeliveredSystemKey())
        XCTAssertTrue(waiting.hasSystemEncryptionElements)
        XCTAssertFalse(waiting.usesLocalSystemKey)
        XCTAssertEqual(waiting.decrypt(sealed), reference)
        XCTAssertFalse(waiting.adoptDeliveredSystemKey(), "The key is here already")
    }

    func testWrongPasswordChangesNothing() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let device = makeDevice()
        device.cloudEncryptionInfoFetched(cloud.info)

        XCTAssertFalse(device.recoverUserKey(password: "wrong horse", cloudReference: cloud.reference))
        XCTAssertFalse(device.recoverUserKey(password: "correct horse", cloudReference: nil))
        XCTAssertEqual(device.encryptionType, .system)
        XCTAssertFalse(device.hasSystemEncryptionElements)
        XCTAssertNil(device.decrypt(cloud.reference))
    }

    /// The device has a salt of its own that isn't the one the cloud was protected with
    func testSaltOfTheCloudWinsOverTheLocalOne() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let device = makeDevice()
        guard case .success = device.create() else { throw XCTSkip("The keychain isn't available in this run") }
        XCTAssertNotEqual(device.cloudEncryptionInfo(cached: .empty).kdfSalt, cloud.info.kdfSalt)
        device.cloudEncryptionInfoFetched(cloud.info)

        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))
        XCTAssertEqual(device.cloudEncryptionInfo(cached: .empty).kdfSalt, cloud.info.kdfSalt)
        XCTAssertEqual(device.decrypt(cloud.reference), reference)
    }

    func testCreateKeepsTheExistingSaltAndSystemKey() throws {
        let device = makeDevice()
        guard case .success = device.create() else { throw XCTSkip("The keychain isn't available in this run") }
        let exported = try XCTUnwrap(device.exportKeys())

        guard case .success = device.create() else { return XCTFail("create failed") }
        let exportedAgain = try XCTUnwrap(device.exportKeys())
        XCTAssertEqual(exported.salt, exportedAgain.salt)
        XCTAssertEqual(exported.systemKey, exportedAgain.systemKey)
    }

    // MARK: - The stand-in system key

    /// Without the system key of the iCloud Keychain the recovered key is sealed with a key that stays on the
    /// device – nothing is put into the iCloud Keychain, where it could replace the real key elsewhere
    func testRecoveryWithoutASystemKeyUsesAKeyThatStaysOnTheDevice() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let name = "SyncUserKeyRecoveryTests.\(UUID().uuidString)"
        let device = makeDevice(named: name)
        device.cloudEncryptionInfoFetched(cloud.info)

        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))
        XCTAssertTrue(device.usesLocalSystemKey)
        // Nothing to export: the iCloud Keychain has no system key from this device
        XCTAssertNil(device.exportKeys()?.systemKey)

        // The app is started again: the stand-in still opens the user's key
        let relaunched = makeDevice(named: name)
        relaunched.cloudEncryptionInfoFetched(cloud.info)
        XCTAssertTrue(relaunched.usesLocalSystemKey)
        XCTAssertEqual(relaunched.encryptionType, .user)
        XCTAssertEqual(relaunched.decrypt(cloud.reference), reference)
    }

    /// The real key shows up later (here: imported from a file) – it takes over what the stand-in sealed
    func testRealSystemKeyReplacesTheStandIn() throws {
        let owner = makeDevice()
        guard case .success = owner.create() else { throw XCTSkip("The keychain isn't available in this run") }
        owner.setUserPassword("correct horse")
        let info = owner.cloudEncryptionInfo(cached: .empty)
        let cloudReference = try XCTUnwrap(owner.encryptionReference)
        let keys = try XCTUnwrap(owner.exportKeys())

        let name = "SyncUserKeyRecoveryTests.\(UUID().uuidString)"
        let device = makeDevice(named: name)
        device.cloudEncryptionInfoFetched(info)
        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloudReference))
        XCTAssertTrue(device.usesLocalSystemKey)

        let result = device.importKeys(
            salt: keys.salt,
            systemKey: keys.systemKey,
            cloudReference: cloudReference,
            cloudEncryption: .user
        )

        XCTAssertEqual(result, .imported)
        XCTAssertFalse(device.usesLocalSystemKey)
        XCTAssertEqual(device.encryptionType, .user)
        XCTAssertEqual(device.decrypt(cloudReference), reference)
        XCTAssertEqual(device.exportKeys()?.systemKey, keys.systemKey)

        let relaunched = makeDevice(named: name)
        XCTAssertFalse(relaunched.usesLocalSystemKey)
        XCTAssertEqual(relaunched.encryptionType, .user)
        XCTAssertEqual(relaunched.decrypt(cloudReference), reference)
    }

    func testChangeOfTheCloudToTheSystemKeyMakesTheStandInTheSystemKey() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let name = "SyncUserKeyRecoveryTests.\(UUID().uuidString)"
        let device = makeDevice(named: name)
        device.cloudEncryptionInfoFetched(cloud.info)
        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))
        XCTAssertTrue(device.usesLocalSystemKey)

        device.setSystemKey(promotingLocalSystemKey: true)
        let sealed = try XCTUnwrap(device.encryptionReference)

        XCTAssertFalse(device.usesLocalSystemKey)
        let keys = try XCTUnwrap(device.exportKeys())
        let other = makeDevice()
        XCTAssertEqual(
            other.importKeys(
                salt: keys.salt,
                systemKey: keys.systemKey,
                cloudReference: sealed,
                cloudEncryption: .system
            ),
            .imported
        )
        XCTAssertEqual(other.decrypt(sealed), reference)

        let relaunched = makeDevice(named: name)
        XCTAssertFalse(relaunched.usesLocalSystemKey)
        XCTAssertEqual(relaunched.encryptionType, .system)
        XCTAssertEqual(relaunched.decrypt(sealed), reference)
    }

    func testSwitchingThisDeviceToTheSystemKeyKeepsTheStandInOnTheDevice() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let name = "SyncUserKeyRecoveryTests.\(UUID().uuidString)"
        let device = makeDevice(named: name)
        device.cloudEncryptionInfoFetched(cloud.info)
        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))

        device.setSystemKey()

        XCTAssertTrue(device.usesLocalSystemKey)
        XCTAssertNil(device.exportKeys())
        let relaunched = makeDevice(named: name)
        XCTAssertTrue(relaunched.usesLocalSystemKey)
        XCTAssertNil(relaunched.exportKeys())
    }

    func testPurgeKeepsTheStandInOnTheDevice() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let device = makeDevice()
        device.cloudEncryptionInfoFetched(cloud.info)
        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))

        device.purge()

        XCTAssertEqual(device.encryptionType, .system)
        XCTAssertTrue(device.usesLocalSystemKey)
        XCTAssertNil(device.exportKeys())
    }

    func testRelaunchWithoutTheUsedKeyKeepsTheStandInOnTheDevice() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let name = "SyncUserKeyRecoveryTests.\(UUID().uuidString)"
        let device = makeDevice(named: name)
        device.cloudEncryptionInfoFetched(cloud.info)
        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removeObject(forKey: "io.twofas.usedKeyKey")
        defaults.removeObject(forKey: "io.twofas.userKeyKey")

        let relaunched = makeDevice(named: name)

        XCTAssertEqual(relaunched.encryptionType, .system)
        XCTAssertTrue(relaunched.usesLocalSystemKey)
        XCTAssertNil(relaunched.exportKeys())
    }

    func testPromotedStandInIsTheSystemKeyAndStillOpensTheUsersKey() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let name = "SyncUserKeyRecoveryTests.\(UUID().uuidString)"
        let device = makeDevice(named: name)
        device.cloudEncryptionInfoFetched(cloud.info)
        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))

        XCTAssertTrue(device.promoteLocalSystemKey())
        XCTAssertFalse(device.promoteLocalSystemKey())

        XCTAssertFalse(device.usesLocalSystemKey)
        XCTAssertNotNil(device.exportKeys())
        let relaunched = makeDevice(named: name)
        XCTAssertFalse(relaunched.usesLocalSystemKey)
        XCTAssertEqual(relaunched.encryptionType, .user)
        XCTAssertEqual(relaunched.decrypt(cloud.reference), reference)
    }

    // MARK: - Deriving off the main thread

    func testPasswordIsVerifiedOffTheMainThread() throws {
        let device = makeDevice()
        guard case .success = device.create() else { throw XCTSkip("The keychain isn't available in this run") }
        device.setUserPassword("correct horse")

        for (password, expected) in [("correct horse", true), ("wrong horse", false)] {
            let verified = expectation(description: password)
            device.verifyUserPassword(password) { isCorrect in
                XCTAssertTrue(Thread.isMainThread)
                XCTAssertEqual(isCorrect, expected, password)
                XCTAssertEqual(isCorrect, device.verifyUserPassword(password))
                verified.fulfill()
            }
            wait(for: [verified], timeout: 10)
        }
    }

    func testPasswordCanNotBeVerifiedWithoutAUsersKey() throws {
        let device = makeDevice()
        guard case .success = device.create() else { throw XCTSkip("The keychain isn't available in this run") }

        let verified = expectation(description: "verified")
        device.verifyUserPassword("correct horse") { isCorrect in
            XCTAssertFalse(isCorrect)
            verified.fulfill()
        }
        wait(for: [verified], timeout: 10)
    }

    /// The key derived in the background and set afterwards is the key `setUserPassword` sets
    func testKeyDerivedOffTheMainThreadIsTheKeyOfThePassword() throws {
        let direct = makeDevice()
        guard case .success = direct.create() else { throw XCTSkip("The keychain isn't available in this run") }
        let keys = try XCTUnwrap(direct.exportKeys())
        direct.setUserPassword("correct horse")
        let cloudReference = try XCTUnwrap(direct.encryptionReference)

        let device = makeDevice()
        XCTAssertEqual(device.importKeys(salt: keys.salt, systemKey: keys.systemKey), .imported)
        let derived = expectation(description: "derived")
        device.deriveUserKey(for: "correct horse", parameters: .current) { key in
            XCTAssertTrue(Thread.isMainThread)
            if let key {
                device.setUserKey(key)
            } else {
                XCTFail("No key")
            }
            derived.fulfill()
        }
        wait(for: [derived], timeout: 10)

        XCTAssertEqual(device.encryptionType, .user)
        XCTAssertEqual(device.decrypt(cloudReference), reference)
        XCTAssertTrue(device.verifyUserPassword("correct horse"))
    }

    // MARK: - Importing keys

    func testImportedSystemKeyMustOpenACloudSealedWithIt() throws {
        let owner = makeDevice()
        guard case .success = owner.create() else { throw XCTSkip("The keychain isn't available in this run") }
        let cloudReference = try XCTUnwrap(owner.encryptionReference)
        let keys = try XCTUnwrap(owner.exportKeys())

        let device = makeDevice()
        let wrongKey = Data(repeating: 7, count: 32)
        XCTAssertEqual(
            device.importKeys(
                salt: keys.salt,
                systemKey: wrongKey,
                cloudReference: cloudReference,
                cloudEncryption: .system
            ),
            .doesNotOpenBackup
        )
        XCTAssertFalse(device.hasSystemEncryptionElements, "Nothing was written")
        XCTAssertNil(device.exportKeys())

        XCTAssertEqual(
            device.importKeys(
                salt: keys.salt,
                systemKey: keys.systemKey,
                cloudReference: cloudReference,
                cloudEncryption: .system
            ),
            .imported
        )
        XCTAssertEqual(device.encryptionType, .system)
        XCTAssertEqual(device.decrypt(cloudReference), reference)
    }

    /// The file carries no user's key – the password is asked for by the sync, and the key is recovered with what
    /// the Info record carries
    func testImportIntoACloudSealedWithAPasswordLeavesThePasswordToTheSync() throws {
        let owner = makeDevice()
        guard case .success = owner.create() else { throw XCTSkip("The keychain isn't available in this run") }
        owner.setUserPassword("correct horse")
        let info = owner.cloudEncryptionInfo(cached: .empty)
        let cloudReference = try XCTUnwrap(owner.encryptionReference)
        let keys = try XCTUnwrap(owner.exportKeys())

        let device = makeDevice()
        device.cloudEncryptionInfoFetched(info)
        XCTAssertEqual(
            device.importKeys(
                salt: keys.salt,
                systemKey: keys.systemKey,
                cloudReference: cloudReference,
                cloudEncryption: .user
            ),
            .imported
        )
        XCTAssertEqual(device.encryptionType, .system)
        XCTAssertEqual(device.exportKeys()?.systemKey, keys.systemKey)
        XCTAssertNil(device.decrypt(cloudReference))

        XCTAssertFalse(device.recoverUserKey(password: "wrong horse", cloudReference: cloudReference))
        XCTAssertEqual(device.encryptionType, .system)

        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloudReference))
        XCTAssertEqual(device.encryptionType, .user)
        XCTAssertEqual(device.decrypt(cloudReference), reference)
        XCTAssertFalse(device.usesLocalSystemKey)
    }

    /// The salt of the file isn't the one the user's key of the cloud was derived with
    func testPasswordAfterAnImportUsesTheSaltOfTheCloud() throws {
        let cloud = try makeProtectedCloud(password: "correct horse")
        let otherSalt = Data(repeating: 3, count: 32)
        XCTAssertNotEqual(Data(otherSalt.prefix(16)), cloud.info.kdfSalt)

        let device = makeDevice()
        device.cloudEncryptionInfoFetched(cloud.info)
        XCTAssertEqual(
            device.importKeys(
                salt: otherSalt,
                systemKey: Data(repeating: 9, count: 32),
                cloudReference: cloud.reference,
                cloudEncryption: .user
            ),
            .imported
        )

        XCTAssertTrue(device.recoverUserKey(password: "correct horse", cloudReference: cloud.reference))
        XCTAssertEqual(device.cloudEncryptionInfo(cached: .empty).kdfSalt, cloud.info.kdfSalt)
        XCTAssertEqual(device.decrypt(cloud.reference), reference)
    }

    /// Without the Info record nothing is derived – the user's key this device has stays in use
    func testImportBeforeTheCloudWasReadKeepsTheUsersKeyOfTheDevice() throws {
        let owner = makeDevice()
        guard case .success = owner.create() else { throw XCTSkip("The keychain isn't available in this run") }
        let keys = try XCTUnwrap(owner.exportKeys())
        owner.setUserPassword("correct horse")
        let cloudReference = try XCTUnwrap(owner.encryptionReference)

        let device = makeDevice()
        XCTAssertEqual(device.importKeys(salt: keys.salt, systemKey: keys.systemKey), .imported)
        XCTAssertEqual(device.encryptionType, .system)
        XCTAssertNil(device.decrypt(cloudReference))

        device.setUserPassword("correct horse")
        XCTAssertEqual(device.importKeys(salt: keys.salt, systemKey: keys.systemKey), .imported)
        XCTAssertEqual(device.encryptionType, .user)
        XCTAssertEqual(device.decrypt(cloudReference), reference)
    }

    func testImportRejectsKeysOfUnexpectedSizes() {
        let device = makeDevice()
        XCTAssertEqual(
            device.importKeys(salt: Data(count: 32), systemKey: Data(count: 16)),
            .invalidKeys
        )
        XCTAssertEqual(
            device.importKeys(salt: Data(count: 4), systemKey: Data(count: 32)),
            .invalidKeys
        )
        XCTAssertNil(device.exportKeys())
    }
}
