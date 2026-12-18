import Foundation

private let formUnreservedCharacters = CharacterSet(
	charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
)

// MARK: - HTTPService

protocol HTTPService {
	func executeRequest<T: Decodable>(_ request: URLRequest) async throws -> T
	func request(url: String, path: String, httpMethod: HTTPMethod, contentType: String, queryItems: [URLQueryItem])
		-> URLRequest?
}

extension HTTPService {
	func request(
		url: String,
		path: String,
		httpMethod: HTTPMethod = .post,
		contentType: String = "application/x-www-form-urlencoded",
		queryItems: [URLQueryItem]
	) -> URLRequest? {
		var urlComponents = URLComponents(string: url)
		urlComponents?.path = path
		guard let url = urlComponents?.url else {
			return nil
		}

		// Parameters go only in the form body. URL errors include the URL, so a query would leak secrets into logs.
		let body = queryItems.map { item in
			let name = formEncode(item.name)
			guard let value = item.value else {
				return name
			}
			return "\(name)=\(formEncode(value))"
		}.joined(separator: "&")

		var request = URLRequest(url: url)
		request.httpMethod = httpMethod.rawValue
		request.setValue(contentType, forHTTPHeaderField: "Content-Type")
		request.httpBody = body.data(using: .utf8)

		return request
	}

	/// Percent-encodes everything except RFC 3986 unreserved characters, so `+`, `&`, `=` and spaces survive form decoding.
	private func formEncode(_ string: String) -> String {
		string.addingPercentEncoding(withAllowedCharacters: formUnreservedCharacters) ?? string
	}

	func executeRequest<T: Decodable>(_ request: URLRequest) async throws -> T {
		// Send the request asynchronously
		let (data, response) = try await URLSession.shared.data(for: request)

		// Check the response status code
		guard let httpResponse = response as? HTTPURLResponse, (200 ... 299).contains(httpResponse.statusCode) else {
			let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
			let statusCode = errorResponse?.status ?? (response as? HTTPURLResponse)?.statusCode ?? 1
			throw NetworkError(code: "\(statusCode)", subStatus: errorResponse?.subStatus)
		}

		return try JSONDecoder().decode(T.self, from: data)
	}
}
