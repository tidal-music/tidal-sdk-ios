import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `SharingSummariesAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await SharingSummariesAPITidal.getResource()
/// ```
public enum SharingSummariesAPITidal {


	/**
     Get multiple sharingSummaries.
     
     - returns: SharingSummariesMultiResourceDataDocument
     */
	public static func sharingSummariesGet(filterSubject: [String], include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> SharingSummariesMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			SharingSummariesAPI.sharingSummariesGetWithRequestBuilder(filterSubject: filterSubject, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get subject relationship (\&quot;to-one\&quot;).
     
     - returns: SharingSummariesSubjectSingleRelationshipDataDocument
     */
	public static func sharingSummariesIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> SharingSummariesSubjectSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			SharingSummariesAPI.sharingSummariesIdRelationshipsSubjectGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}
}
