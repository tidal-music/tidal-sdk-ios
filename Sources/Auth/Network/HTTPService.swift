import Foundation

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
		var bodyComponents = URLComponents()
		bodyComponents.queryItems = queryItems

		var request = URLRequest(url: url)
		request.httpMethod = httpMethod.rawValue
		request.setValue(contentType, forHTTPHeaderField: "Content-Type")
		request.httpBody = bodyComponents.query?.data(using: .utf8)

		return request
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
