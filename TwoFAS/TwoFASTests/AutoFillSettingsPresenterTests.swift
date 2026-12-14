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
import Observation
import Common
@testable import TwoFAS

final class AutoFillSettingsPresenterTests: XCTestCase {
    private var flowController: FlowControllerSpy!
    private var interactor: InteractorFake!

    override func setUp() {
        super.setUp()
        flowController = FlowControllerSpy()
        interactor = InteractorFake()
    }

    override func tearDown() {
        flowController = nil
        interactor = nil
        super.tearDown()
    }

    private func makePresenter() -> AutoFillSettingsPresenter {
        AutoFillSettingsPresenter(flowController: flowController, interactor: interactor)
    }

    private func bypassCell(in presenter: AutoFillSettingsPresenter) -> AutoFillSettingsCell? {
        presenter.sections.flatMap(\.cells).first { $0.kind == .bypassPIN }
    }

    private func enableCell(in presenter: AutoFillSettingsPresenter) -> AutoFillSettingsCell? {
        presenter.sections.flatMap(\.cells).first { $0.kind == .enable }
    }

    func testBypassRowHiddenWithoutPIN() {
        interactor.canBypassPIN = false
        let presenter = makePresenter()
        presenter.viewWillAppear()

        XCTAssertNil(bypassCell(in: presenter))
        XCTAssertNotNil(enableCell(in: presenter))
    }

    func testBypassRowHiddenWhenPasscodeRequiredByMDM() {
        // The interactor reports canBypassPIN == false while the MDM requires a passcode
        interactor.canBypassPIN = false
        interactor.isPINBypassEnabled = true
        let presenter = makePresenter()
        presenter.viewWillAppear()

        XCTAssertNil(bypassCell(in: presenter))
    }

    func testBypassRowShownWhenAllowed() {
        interactor.canBypassPIN = true
        let presenter = makePresenter()
        presenter.viewWillAppear()

        XCTAssertNotNil(bypassCell(in: presenter))
    }

    func testEnableRowShowsLastKnownValueUntilTheSystemStateIsRead() async {
        let presenter = makePresenter()
        presenter.viewWillAppear()

        guard case .value(let before, _) = enableCell(in: presenter)?.accessory else {
            return XCTFail("Expected a value accessory")
        }
        XCTAssertEqual(before, T.Autofill.statusOff)

        interactor.enabledInSystem = true
        await presenter.refreshSystemState()

        guard case .value(let after, _) = enableCell(in: presenter)?.accessory else {
            return XCTFail("Expected a value accessory")
        }
        XCTAssertEqual(after, T.Autofill.statusOn)
    }

    func testBecomingActiveRefreshesTheSystemState() async {
        let presenter = makePresenter()
        presenter.viewWillAppear()
        await presenter.refreshSystemState()
        interactor.enabledInSystem = true

        presenter.handleBecomeActive()
        await presenter.pendingTask?.value

        guard case .value(let value, _) = enableCell(in: presenter)?.accessory else {
            return XCTFail("Expected a value accessory")
        }
        XCTAssertEqual(value, T.Autofill.statusOn)
    }

    func testEnableTapRequestsWhenOff() async {
        interactor.enabledInSystem = false
        let presenter = makePresenter()
        presenter.viewWillAppear()
        await presenter.refreshSystemState()

        presenter.handleEnableTap()
        await presenter.pendingTask?.value

        XCTAssertEqual(interactor.requestToEnableCalls, 1)
        XCTAssertEqual(interactor.openSystemSettingsCalls, 0)
    }

    func testEnableTapOpensSettingsWhenOn() async {
        interactor.enabledInSystem = true
        let presenter = makePresenter()
        presenter.viewWillAppear()
        await presenter.refreshSystemState()

        presenter.handleEnableTap()
        await presenter.pendingTask?.value

        XCTAssertEqual(interactor.openSystemSettingsCalls, 1)
        XCTAssertEqual(interactor.requestToEnableCalls, 0)
    }

    func testEnableTapRefreshesStateAfterTheRequest() async {
        interactor.enabledInSystem = false
        interactor.enabledAfterRequest = true
        let presenter = makePresenter()
        presenter.viewWillAppear()
        await presenter.refreshSystemState()

        presenter.handleEnableTap()
        await presenter.pendingTask?.value

        guard case .value(let value, _) = enableCell(in: presenter)?.accessory else {
            return XCTFail("Expected a value accessory")
        }
        XCTAssertEqual(value, T.Autofill.statusOn)
    }

    func testEnablingBypassRequiresPINVerification() {
        interactor.canBypassPIN = true
        interactor.isPINBypassEnabled = false
        let presenter = makePresenter()
        presenter.viewWillAppear()

        presenter.handleBypassToggle()

        XCTAssertEqual(flowController.toVerifyPINCalls, 1)
        XCTAssertTrue(interactor.setBypassCalls.isEmpty)
        guard case .toggle(let isOn) = bypassCell(in: presenter)?.accessory else {
            return XCTFail("Expected a toggle accessory")
        }
        XCTAssertFalse(isOn)

        presenter.handlePINVerified()

        XCTAssertEqual(interactor.setBypassCalls, [true])
        guard case .toggle(let isOnAfter) = bypassCell(in: presenter)?.accessory else {
            return XCTFail("Expected a toggle accessory")
        }
        XCTAssertTrue(isOnAfter)
    }

    func testCancelledPINVerificationRebuildsBypassRowAsOff() {
        interactor.canBypassPIN = true
        interactor.isPINBypassEnabled = false
        let presenter = makePresenter()
        presenter.viewWillAppear()
        presenter.handleBypassToggle()
        var sectionsChanged = false
        withObservationTracking {
            _ = presenter.sections
        } onChange: {
            sectionsChanged = true
        }

        presenter.handlePINCancelled()

        // The switch the user flipped is drawn anew from the stored state
        XCTAssertTrue(sectionsChanged)
        XCTAssertTrue(interactor.setBypassCalls.isEmpty)
        guard case .toggle(let isOn) = bypassCell(in: presenter)?.accessory else {
            return XCTFail("Expected a toggle accessory")
        }
        XCTAssertFalse(isOn)
    }

    func testDisablingBypassIsImmediate() {
        interactor.canBypassPIN = true
        interactor.isPINBypassEnabled = true
        let presenter = makePresenter()
        presenter.viewWillAppear()

        presenter.handleBypassToggle()

        XCTAssertEqual(flowController.toVerifyPINCalls, 0)
        XCTAssertEqual(interactor.setBypassCalls, [false])
        guard case .toggle(let isOn) = bypassCell(in: presenter)?.accessory else {
            return XCTFail("Expected a toggle accessory")
        }
        XCTAssertFalse(isOn)
    }

    func testBlockedDisablesEnableRowAndHidesBypass() {
        interactor.isBlocked = true
        interactor.canBypassPIN = true
        let presenter = makePresenter()
        presenter.viewWillAppear()

        XCTAssertEqual(enableCell(in: presenter)?.isEnabled, false)
        XCTAssertNil(bypassCell(in: presenter))
        let section = presenter.sections.first { $0.cells.contains { $0.kind == .enable } }
        XCTAssertEqual(section?.footer, T.Autofill.managedByOrganization)
    }

    func testBlockedEnableTapDoesNothing() async {
        interactor.isBlocked = true
        let presenter = makePresenter()
        presenter.viewWillAppear()

        presenter.handleEnableTap()
        await presenter.pendingTask?.value

        XCTAssertEqual(interactor.requestToEnableCalls, 0)
        XCTAssertEqual(interactor.openSystemSettingsCalls, 0)
    }

    func testNotBlockedKeepsTheExplanatoryFooter() {
        let presenter = makePresenter()
        presenter.viewWillAppear()

        let section = presenter.sections.first { $0.cells.contains { $0.kind == .enable } }
        XCTAssertEqual(enableCell(in: presenter)?.isEnabled, true)
        XCTAssertEqual(section?.footer, T.Autofill.enableFooter)
    }
}

private final class FlowControllerSpy: AutoFillSettingsFlowControlling {
    private(set) var toVerifyPINCalls = 0

    func toVerifyPIN() {
        toVerifyPINCalls += 1
    }
}

private final class InteractorFake: AutoFillSettingsModuleInteracting {
    var enabledInSystem = false
    var enabledAfterRequest = false
    var isBlocked = false
    var canBypassPIN = true
    var isPINBypassEnabled = false

    private(set) var requestToEnableCalls = 0
    private(set) var openSystemSettingsCalls = 0
    private(set) var setBypassCalls: [Bool] = []

    func isEnabledInSystem() async -> Bool { enabledInSystem }

    func requestToEnable() async -> Bool {
        requestToEnableCalls += 1
        enabledInSystem = enabledAfterRequest
        return enabledAfterRequest
    }

    func openSystemSettings() {
        openSystemSettingsCalls += 1
    }

    func setPINBypassEnabled(_ enabled: Bool) {
        setBypassCalls.append(enabled)
        isPINBypassEnabled = enabled
    }
}
