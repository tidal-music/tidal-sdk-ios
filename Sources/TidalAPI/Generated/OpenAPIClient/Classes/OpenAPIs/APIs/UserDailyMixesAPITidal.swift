import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `UserDailyMixesAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await UserDailyMixesAPITidal.getResource()
/// ```
public enum UserDailyMixesAPITidal {


	/**
     Get single userDailyMixe.
     
     - returns: UserDailyMixesSingleResourceDataDocument
     */
	public static func userDailyMixesIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, locale: String? = nil, replaceMedia: String? = nil) async throws -> UserDailyMixesSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			UserDailyMixesAPI.userDailyMixesIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, locale: locale, replaceMedia: replaceMedia)
		}
	}


	/**
     Get items relationship (\&quot;to-many\&quot;).
     
     - returns: UserDailyMixesItemsMultiRelationshipDataDocument
     */
	public static func userDailyMixesIdRelationshipsItemsGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, locale: String? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> UserDailyMixesItemsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			UserDailyMixesAPI.userDailyMixesIdRelationshipsItemsGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, locale: locale, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}
}
