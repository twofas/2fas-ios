//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2026 Two Factor Authentication Service, Inc.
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
@testable import Data

final class AutoFillListContentTests: XCTestCase {
    private func service(_ secret: String) -> AutoFillService {
        AutoFillService(
            secret: secret,
            name: secret,
            account: nil,
            issuer: nil,
            serviceTypeID: nil,
            iconType: .label,
            iconTypeID: IconTypeID(),
            labelTitle: "NA",
            labelColor: .default,
            period: .period30,
            digits: .digits6,
            algorithm: .SHA1,
            tokenType: .totp
        )
    }
    
    private lazy var a = service("AAAA")
    private lazy var b = service("BBBB")
    private lazy var c = service("CCCC")
    
    private lazy var categories = [
        AutoFillCategory(name: nil, services: [a]),
        AutoFillCategory(name: "Work", services: [b, c])
    ]
    
    // MARK: sections
    
    func testSuggestedOnTopThenCategoriesInOrder() {
        let sections = AutoFillListContent.sections(categories: categories, suggested: [c], isSearching: false)
        XCTAssertEqual(
            sections,
            [
                AutoFillListSection(kind: .suggested, services: [c]),
                AutoFillListSection(kind: .category(name: nil), services: [a]),
                AutoFillListSection(kind: .category(name: "Work"), services: [b, c])
            ]
        )
    }
    
    func testNoSuggestedSectionWithoutSuggestions() {
        let sections = AutoFillListContent.sections(categories: categories, suggested: [], isSearching: false)
        XCTAssertEqual(sections.map(\.kind), [.category(name: nil), .category(name: "Work")])
    }
    
    func testNoSuggestedSectionWhileSearching() {
        let sections = AutoFillListContent.sections(categories: categories, suggested: [c], isSearching: true)
        XCTAssertEqual(sections.map(\.kind), [.category(name: nil), .category(name: "Work")])
    }
    
    func testCategoriesWithoutServicesAreLeftOut() {
        let sections = AutoFillListContent.sections(
            categories: [AutoFillCategory(name: nil, services: []), AutoFillCategory(name: "Work", services: [b])],
            suggested: [],
            isSearching: false
        )
        XCTAssertEqual(sections, [AutoFillListSection(kind: .category(name: "Work"), services: [b])])
    }
    
    // MARK: searchPhrase
    
    func testSearchPhraseIsTrimmedAndBlankMeansNoSearch() {
        XCTAssertNil(AutoFillListContent.searchPhrase(""))
        XCTAssertNil(AutoFillListContent.searchPhrase("  \n"))
        XCTAssertEqual(AutoFillListContent.searchPhrase(" git "), "git")
    }
    
    // MARK: emptyState
    
    func testEmptyStateWithoutServicesAtAll() {
        XCTAssertEqual(AutoFillListContent.emptyState(hasServices: false, sections: []), .noServices)
    }
    
    func testEmptyStateWhenSearchFindsNothing() {
        XCTAssertEqual(AutoFillListContent.emptyState(hasServices: true, sections: []), .noSearchResults)
    }
    
    func testNoEmptyStateWithSections() {
        let sections = AutoFillListContent.sections(categories: categories, suggested: [], isSearching: false)
        XCTAssertNil(AutoFillListContent.emptyState(hasServices: true, sections: sections))
    }
}
