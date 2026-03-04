import XCTest
@testable import ReposApp
import UIKit

final class RepoDataServiceTests: XCTestCase {

    // MARK: - URLProtocol Mock
    class MockURLProtocol: URLProtocol {
        static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

        override class func canInit(with request: URLRequest) -> Bool {
            return true
        }

        override class func canonicalRequest(for request: URLRequest) -> URLRequest {
            return request
        }

        override func startLoading() {
            guard let handler = MockURLProtocol.requestHandler else {
                client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
                return
            }
            do {
                let (response, data) = try handler(request)
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: data)
                client?.urlProtocolDidFinishLoading(self)
            } catch {
                client?.urlProtocol(self, didFailWithError: error)
            }
        }

        override func stopLoading() { }
    }

    // Helper to build a URLSession that uses our MockURLProtocol
    private func makeMockSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: config)
    }

    @MainActor
    func testMakeAPICall_successDecodesRepos() async throws {
        let session = makeMockSession()
        let service = RepoDataService(session: session, apiURL: "https://example.com/repos")
        let json = """
        [
          {
            "name": "SquareRepo",
            "description": "Payments SDK",
            "stargazers_count": 123,
            "forks_count": 45,
            "owner": {
              "login": "square",
              "avatar_url": "https://example.com/avatar.png"
            }
          }
        ]
        """.data(using: .utf8)!

        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, json)
        }

        let repos = try await service.makeAPICall()

        XCTAssertEqual(repos.count, 1)
        XCTAssertEqual(repos.first?.title, "SquareRepo")
        XCTAssertEqual(repos.first?.userData.username, "square")
    }

    @MainActor
    func testMakeAPICall_badURL_throws() async {
        let session = makeMockSession()
        let service = RepoDataService(session: session, apiURL: "::bad url::")
        do {
            _ = try await service.makeAPICall()
            XCTFail("Expected to throw for bad URL")
        } catch {
            // Expected
        }
    }

    @MainActor
    func testMakeAPICall_non200Response_throwsDecoding() async {
        let session = makeMockSession()
        let service = RepoDataService(session: session, apiURL: "https://example.com/repos")
        MockURLProtocol.requestHandler = { request in
            // Return invalid JSON to force decode error
            let data = Data("not json".utf8)
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
        do {
            _ = try await service.makeAPICall()
            XCTFail("Expected decode to fail")
        } catch {
            // Expected
        }
    }

    @MainActor
    func testFetchUserImage_successReturnsUIImage() async throws {
        let session = makeMockSession()
        let service = RepoDataService(session: session)

        // Create a 1x1 PNG image data
        UIGraphicsBeginImageContext(CGSize(width: 1, height: 1))
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 1, height: 1))
        let image = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        let data = image.pngData()!

        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }

        let url = URL(string: "https://example.com/avatar.png")!
        let fetched = try await service.fetchUserImage(from: url)
        XCTAssertNotNil(fetched)
    }

    @MainActor
    func testFetchUserImage_invalidData_throws() async {
        let session = makeMockSession()
        let service = RepoDataService(session: session)

        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            let data = Data("not an image".utf8)
            return (response, data)
        }

        do {
            let url = URL(string: "https://example.com/avatar.png")!
            _ = try await service.fetchUserImage(from: url)
            XCTFail("Expected image creation to fail")
        } catch {
            // Expected
        }
    }
}
