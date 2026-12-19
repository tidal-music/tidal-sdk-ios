import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `UserOfflineMixesAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await UserOfflineMixesAPITidal.getResource()
/// ```
public enum UserOfflineMixesAPITidal {


	/**
     Get single userOfflineMixe.
     
     - returns: UserOfflineMixesSingleResourceDataDocument
     */
	public static func userOfflineMixesIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, locale: String? = nil, replaceMedia: String? = nil) async throws -> UserOfflineMixesSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			UserOfflineMixesAPI.userOfflineMixesIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, locale: locale, replaceMedia: replaceMedia)
		}
	}


	/**
     Get items relationship (\&quot;to-many\&quot;).
     
     - returns: UserOfflineMixesItemsMultiRelationshipDataDocument
     */
	public static func userOfflineMixesIdRelationshipsItemsGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, locale: String? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> UserOfflineMixesItemsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			UserOfflineMixesAPI.userOfflineMixesIdRelationshipsItemsGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, locale: locale, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}
}
