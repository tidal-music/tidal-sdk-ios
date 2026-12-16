@testable import Auth
import XCTest

final class HTTPServiceTests: XCTestCase {
	private struct Service: HTTPService {}

	func testRequestSendsParametersOnlyInBody() throws {
		let request = try XCTUnwrap(
			Service().request(
				url: "https://auth.tidal.com",
				path: "/v1/oauth2/token",
				queryItems: [
					URLQueryItem(name: "refresh_token", value: "secret-token"),
					URLQueryItem(name: "client_secret", value: "s3cret"),
				]
			)
		)

		XCTAssertEqual(request.url?.absoluteString, "https://auth.tidal.com/v1/oauth2/token")
		XCTAssertNil(request.url?.query)
		XCTAssertEqual(request.httpMethod, "POST")
		XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/x-www-form-urlencoded")
		let body = try XCTUnwrap(request.httpBody.flatMap { String(data: $0, encoding: .utf8) })
		XCTAssertEqual(body, "refresh_token=secret-token&client_secret=s3cret")
	}
}
