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
import Data
@testable import TwoFAS

final class ComposeServiceAutoFillPresenterTests: XCTestCase {
    private var interactor: InteractorFake!

    override func setUp() {
        super.setUp()
        interactor = InteractorFake()
    }

    override func tearDown() {
        interactor = nil
        super.tearDown()
    }

    private func makePresenter() -> ComposeServiceAutoFillPresenter {
        let presenter = ComposeServiceAutoFillPresenter(interactor: interactor)
        presenter.viewWillAppear()
        return presenter
    }

    func testViewWillAppearLoadsRows() {
        interactor.stored = [InteractorFake.association("b.com"), InteractorFake.association("a.com")]
        let presenter = makePresenter()

        XCTAssertEqual(presenter.rows.map(\.host), ["a.com", "b.com"])
    }

    func testAddTrimsAndClearsField() {
        interactor.stored = [InteractorFake.association("z.com")]
        let presenter = makePresenter()
        presenter.newAddress = "  https://www.example.com/login \n"

        presenter.handleAdd()

        XCTAssertEqual(interactor.addedRawHosts, ["https://www.example.com/login"])
        XCTAssertEqual(presenter.newAddress, "")
        XCTAssertNil(presenter.error)
        XCTAssertEqual(presenter.rows.map(\.host), ["example.com", "z.com"])
    }

    func testInvalidShowsError() {
        interactor.stored = [InteractorFake.association("a.com")]
        let presenter = makePresenter()
        presenter.newAddress = "not a host"
        interactor.addResult = .invalidHost

        presenter.handleAdd()

        XCTAssertEqual(presenter.error, T.Autofill.addressInvalid)
        XCTAssertEqual(presenter.newAddress, "not a host")
        XCTAssertEqual(presenter.rows.map(\.host), ["a.com"])
    }

    func testDuplicateShowsError() {
        interactor.stored = [InteractorFake.association("a.com")]
        let presenter = makePresenter()
        presenter.newAddress = "a.com"
        interactor.addResult = .duplicate

        presenter.handleAdd()

        XCTAssertEqual(presenter.error, T.Autofill.addressDuplicate)
        XCTAssertEqual(presenter.newAddress, "a.com")
        XCTAssertEqual(presenter.rows.map(\.host), ["a.com"])
    }

    func testErrorClearsWhenTextChanges() {
        let presenter = makePresenter()
        presenter.newAddress = "bad"
        interactor.addResult = .invalidHost
        presenter.handleAdd()
        XCTAssertNotNil(presenter.error)

        presenter.newAddress = "bad2"

        XCTAssertNil(presenter.error)
    }

    func testEmptyInputDoesNothing() {
        let presenter = makePresenter()
        presenter.newAddress = "  \n "

        presenter.handleAdd()

        XCTAssertTrue(interactor.addedRawHosts.isEmpty)
        XCTAssertNil(presenter.error)
    }

    func testSelectionAsksForConfirmation() {
        let row = InteractorFake.association("a.com")
        interactor.stored = [row]
        let presenter = makePresenter()

        presenter.handleSelection(row)

        XCTAssertEqual(presenter.pendingDeletion, row)
        XCTAssertTrue(presenter.isDeleteAlertPresented)
        XCTAssertTrue(interactor.removed.isEmpty)
    }

    func testConfirmDeletionRemovesRow() {
        let first = InteractorFake.association("a.com")
        let second = InteractorFake.association("b.com")
        interactor.stored = [first, second]
        let presenter = makePresenter()
        presenter.handleSelection(first)

        presenter.handleConfirmDeletion()

        XCTAssertEqual(interactor.removed, [first])
        XCTAssertEqual(presenter.rows, [second])
        XCTAssertNil(presenter.pendingDeletion)
    }

    func testConfirmDeletionWithoutPendingDoesNothing() {
        interactor.stored = [InteractorFake.association("a.com")]
        let presenter = makePresenter()

        presenter.handleConfirmDeletion()

        XCTAssertTrue(interactor.removed.isEmpty)
    }
}

private final class InteractorFake: ComposeServiceAutoFillModuleInteracting {
    var stored: [AutoFillAssociation] = []
    var addResult: AutoFillAddResult?
    private(set) var addedRawHosts: [String] = []
    private(set) var removed: [AutoFillAssociation] = []

    static func association(_ host: String) -> AutoFillAssociation {
        AutoFillAssociation(id: UUID(), secret: "SECRET", host: host, createdAt: Date())
    }

    func list() -> [AutoFillAssociation] {
        stored.sorted { $0.host < $1.host }
    }

    func add(rawHost: String) -> AutoFillAddResult {
        addedRawHosts.append(rawHost)
        if let addResult { return addResult }
        let association = Self.association(rawHost.replacingOccurrences(of: "https://www.", with: "")
            .components(separatedBy: "/").first ?? rawHost)
        stored.append(association)
        return .added(association)
    }

    func remove(_ association: AutoFillAssociation) {
        removed.append(association)
        stored.removeAll { $0.id == association.id }
    }
}
