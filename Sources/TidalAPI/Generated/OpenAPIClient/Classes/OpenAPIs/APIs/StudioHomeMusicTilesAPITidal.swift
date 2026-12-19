import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `StudioHomeMusicTilesAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await StudioHomeMusicTilesAPITidal.getResource()
/// ```
public enum StudioHomeMusicTilesAPITidal {


	/**
     Get single studioHomeMusicTile.
     
     - returns: StudioHomeMusicTilesSingleResourceDataDocument
     */
	public static func studioHomeMusicTilesIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> StudioHomeMusicTilesSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			StudioHomeMusicTilesAPI.studioHomeMusicTilesIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get items relationship (\&quot;to-many\&quot;).
     
     - returns: StudioHomeMusicTilesItemsMultiRelationshipDataDocument
     */
	public static func studioHomeMusicTilesIdRelationshipsItemsGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> StudioHomeMusicTilesItemsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			StudioHomeMusicTilesAPI.studioHomeMusicTilesIdRelationshipsItemsGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}
}
