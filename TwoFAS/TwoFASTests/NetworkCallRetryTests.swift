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
@testable import NetworkStack

// swiftlint:disable:next balanced_xctest_lifecycle
final class NetworkCallRetryTests: XCTestCase {
    private struct Request: NetworkRequestFormat {
        let method: HTTPMethod = .GET
        let path = "mobile/devices/device/browser_extensions/2fa_requests"
        let requiresSignature: Bool
    }
    
    override func setUp() {
        super.setUp()
        StubURLProtocol.reset()
    }
    
    func testUnauthorizedSignedRequestIsRetriedOnceWithNewSignature() {
        // GIVEN
        StubURLProtocol.statuses = [401, 200]
        // WHEN
        let result = perform(Request(requiresSignature: true))
        // THEN
        guard case .success = result else { return XCTFail("Expected success, got \(result)") }
        let requests = StubURLProtocol.requests
        XCTAssertEqual(requests.count, 2)
        let nonces = requests.compactMap { $0.value(forHTTPHeaderField: NetworkRequestSigner.Header.nonce) }
        XCTAssertEqual(Set(nonces).count, 2, "Retried request has to carry a new nonce")
        let signatures = requests.compactMap { $0.value(forHTTPHeaderField: NetworkRequestSigner.Header.signature) }
        XCTAssertEqual(Set(signatures).count, 2, "Retried request has to carry a new signature")
    }
    
    func testUnauthorizedSignedRequestGivesUpAfterSingleRetry() {
        // GIVEN
        StubURLProtocol.statuses = [401, 401, 200]
        // WHEN
        let result = perform(Request(requiresSignature: true))
        // THEN
        guard case .failure(.connection(error: .serverHTTPError(status: 401, _))) = result else {
            return XCTFail("Expected 401, got \(result)")
        }
        XCTAssertEqual(StubURLProtocol.requests.count, 2)
    }
    
    func testUnauthorizedUnsignedRequestIsNotRetried() {
        // GIVEN
        StubURLProtocol.statuses = [401, 200]
        // WHEN
        let result = perform(Request(requiresSignature: false))
        // THEN
        guard case .failure(.connection(error: .serverHTTPError(status: 401, _))) = result else {
            return XCTFail("Expected 401, got \(result)")
        }
        XCTAssertEqual(StubURLProtocol.requests.count, 1)
    }
    
    func testRequestWhichCantBeSignedIsNotRetried() {
        // GIVEN
        StubURLProtocol.statuses = [401, 200]
        // WHEN
        let result = perform(Request(requiresSignature: true), signPayload: { _ in nil })
        // THEN
        guard case .failure = result else { return XCTFail("Expected failure, got \(result)") }
        XCTAssertEqual(StubURLProtocol.requests.count, 1)
    }
    
    func testOtherErrorOfSignedRequestIsNotRetried() {
        // GIVEN
        StubURLProtocol.statuses = [500, 200]
        // WHEN
        let result = perform(Request(requiresSignature: true))
        // THEN
        guard case .failure(.connection(error: .serverHTTPError(status: 500, _))) = result else {
            return XCTFail("Expected 500, got \(result)")
        }
        XCTAssertEqual(StubURLProtocol.requests.count, 1)
    }
    
    private func perform(
        _ request: Request,
        signPayload: @escaping (Data) -> Data? = { _ in Data(UUID().uuidString.utf8) }
    ) -> Result<Void, NetworkError> {
        let call = NetworkCall(
            baseURL: URL(string: "https://example.com")!,
            notificationsBaseURL: URL(string: "https://example.com")!,
            requestSigner: NetworkRequestSigner(signPayload: signPayload, currentDate: { Date() }),
            protocolClasses: [StubURLProtocol.self]
        )
        let finished = expectation(description: "Call finished")
        var result: Result<Void, NetworkError>!
        call.handleCall(with: request) { (callResult: Result<Void, NetworkError>) in
            result = callResult
            finished.fulfill()
        }
        wait(for: [finished], timeout: 5)
        return result
    }
}

private final class StubURLProtocol: URLProtocol {
    private static let lock = NSLock()
    private static var _statuses: [Int] = []
    private static var _requests: [URLRequest] = []
    
    static var statuses: [Int] {
        get { lock.withLock { _statuses } }
        set { lock.withLock { _statuses = newValue } }
    }
    
    static var requests: [URLRequest] { lock.withLock { _requests } }
    
    static func reset() {
        lock.withLock {
            _statuses = []
            _requests = []
        }
    }
    
    // swiftlint:disable:next static_over_final_class
    override class func canInit(with request: URLRequest) -> Bool { true }
    // swiftlint:disable:next static_over_final_class
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    
    override func startLoading() {
        let status = Self.lock.withLock {
            Self._requests.append(request)
            return Self._statuses.isEmpty ? 200 : Self._statuses.removeFirst()
        }
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: status,
            httpVersion: "HTTP/1.1",
            headerFields: nil
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data())
        client?.urlProtocolDidFinishLoading(self)
    }
    
    override func stopLoading() {}
}
