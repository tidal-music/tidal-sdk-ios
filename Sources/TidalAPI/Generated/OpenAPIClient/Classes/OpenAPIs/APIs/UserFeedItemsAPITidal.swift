import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `UserFeedItemsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await UserFeedItemsAPITidal.getResource()
/// ```
public enum UserFeedItemsAPITidal {


	/**
	 * enum for parameter filterSurface
	 */
	public enum FilterSurface_userFeedItemsGet: String, CaseIterable {
		case inbox = "INBOX"
		case feed = "FEED"

		func toUserFeedItemsAPIEnum() -> UserFeedItemsAPI.FilterSurface_userFeedItemsGet {
			switch self {
			case .inbox: return .inbox
			case .feed: return .feed
			}
		}
	}

	/**
     Get multiple userFeedItems.
     
     - returns: UserFeedItemsMultiResourceDataDocument
     */
	public static func userFeedItemsGet(filterOwnersId: [String], filterSurface: UserFeedItemsAPITidal.FilterSurface_userFeedItemsGet, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> UserFeedItemsMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			UserFeedItemsAPI.userFeedItemsGetWithRequestBuilder(filterOwnersId: filterOwnersId, filterSurface: filterSurface.toUserFeedItemsAPIEnum(), include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}


	/**
     Get actors relationship (\&quot;to-many\&quot;).
     
     - returns: UserFeedItemsActorsMultiRelationshipDataDocument
     */
	public static func userFeedItemsIdRelationshipsActorsGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> UserFeedItemsActorsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			UserFeedItemsAPI.userFeedItemsIdRelationshipsActorsGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}


	/**
     Get comment relationship (\&quot;to-one\&quot;).
     
     - returns: UserFeedItemsCommentSingleRelationshipDataDocument
     */
	public static func userFeedItemsIdRelationshipsCommentGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> UserFeedItemsCommentSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			UserFeedItemsAPI.userFeedItemsIdRelationshipsCommentGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get subject relationship (\&quot;to-one\&quot;).
     
     - returns: UserFeedItemsSubjectSingleRelationshipDataDocument
     */
	public static func userFeedItemsIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> UserFeedItemsSubjectSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			UserFeedItemsAPI.userFeedItemsIdRelationshipsSubjectGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}
}
