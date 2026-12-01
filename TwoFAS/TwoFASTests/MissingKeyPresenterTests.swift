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
import Common
@testable import TwoFAS

final class MissingKeyPresenterTests: XCTestCase {
    private var flowController: FlowControllerSpy!
    private var interactor: InteractorSpy!

    override func setUp() {
        super.setUp()
        flowController = FlowControllerSpy()
        interactor = InteractorSpy()
    }

    override func tearDown() {
        flowController = nil
        interactor = nil
        super.tearDown()
    }

    private func makePresenter(_ kind: MissingKeyKind) -> MissingKeyPresenter {
        MissingKeyPresenter(flowController: flowController, interactor: interactor, kind: kind)
    }

    func testMissingSystemKeyOfAPasswordProtectedBackupOffersANewKeyAndNoClearing() {
        let presenter = makePresenter(.localSystemKey)

        XCTAssertEqual(presenter.title, T.Backup.missingKeyTitleLocalSystem)
        XCTAssertEqual(presenter.message, T.Backup.missingKeyLocalSystemMsg)
        XCTAssertTrue(presenter.canCreateSystemKey)
        XCTAssertFalse(presenter.canClearBackup)
        XCTAssertFalse(presenter.canEnterPassword)
    }

    func testAllKeysMissingAsksForThePasswordWithoutClearing() {
        let presenter = makePresenter(.encryptionError(.missingAllKeys))

        XCTAssertTrue(presenter.canEnterPassword)
        XCTAssertFalse(presenter.canClearBackup)
        XCTAssertFalse(presenter.canCreateSystemKey)
        XCTAssertNil(presenter.message)
    }

    /// Someone who doesn't know the password any more: clearing the backup is what is left
    func testAllKeysMissingOffersClearingAfterAWrongPassword() {
        let presenter = makePresenter(.encryptionError(.missingAllKeys))
        presenter.onEnterPassword()
        presenter.password = "a wrong password"

        presenter.onCheckPassword()

        XCTAssertTrue(presenter.isPasswordWrong)
        XCTAssertTrue(presenter.canClearBackup)
        XCTAssertEqual(flowController.resolved, 0)
    }

    func testMissingUserKeyAsksForThePasswordAndAllowsClearing() {
        let presenter = makePresenter(.encryptionError(.missingUserKey))

        XCTAssertTrue(presenter.canEnterPassword)
        XCTAssertTrue(presenter.canClearBackup)
        XCTAssertFalse(presenter.canCreateSystemKey)
    }

    func testMissingSystemKeyOfASystemKeyBackupAllowsClearingOnly() {
        let presenter = makePresenter(.encryptionError(.missingSystemKey))

        XCTAssertFalse(presenter.canEnterPassword)
        XCTAssertTrue(presenter.canClearBackup)
        XCTAssertFalse(presenter.canCreateSystemKey)
    }

    func testNewSystemKeyIsCreatedOnlyAfterConfirmation() {
        let presenter = makePresenter(.localSystemKey)

        presenter.onCreateSystemKey()

        XCTAssertEqual(flowController.createConfirmations.count, 1)
        XCTAssertEqual(interactor.promotions, 0)
        XCTAssertEqual(flowController.resolved, 0)

        flowController.createConfirmations.first?()

        XCTAssertEqual(interactor.promotions, 1)
        XCTAssertEqual(flowController.resolved, 1)
    }

    func testCancelledConfirmationCreatesNothing() {
        let presenter = makePresenter(.localSystemKey)

        presenter.onCreateSystemKey()
        presenter.close()

        XCTAssertEqual(interactor.promotions, 0)
        XCTAssertEqual(interactor.erasures, 0)
        XCTAssertEqual(flowController.resolved, 0)
        XCTAssertEqual(flowController.closed, 1)
    }
}

private final class FlowControllerSpy: MissingKeyFlowControlling {
    private(set) var importKeys = 0
    private(set) var clearConfirmations: [() -> Void] = []
    private(set) var createConfirmations: [() -> Void] = []
    private(set) var clearFailures = 0
    private(set) var resolved = 0
    private(set) var closed = 0

    func toImportKeys() { importKeys += 1 }
    func toClearBackupConfirmation(confirm: @escaping () -> Void) { clearConfirmations.append(confirm) }
    func toCreateSystemKeyConfirmation(confirm: @escaping () -> Void) { createConfirmations.append(confirm) }
    func toClearBackupFailed() { clearFailures += 1 }
    func resolve() { resolved += 1 }
    func close() { closed += 1 }
}

private final class InteractorSpy: MissingKeyModuleInteracting {
    private(set) var erasures = 0
    private(set) var promotions = 0

    func eraseBackupAndCreateNewKeys(completion: @escaping (Bool) -> Void) {
        erasures += 1
        completion(true)
    }

    func recoverWithPassword(_ password: String, completion: @escaping (Bool) -> Void) {
        completion(false)
    }

    func promoteLocalSystemKey() {
        promotions += 1
    }
}
