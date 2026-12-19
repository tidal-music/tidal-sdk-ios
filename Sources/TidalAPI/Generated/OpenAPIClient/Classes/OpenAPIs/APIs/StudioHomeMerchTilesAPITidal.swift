import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `StudioHomeMerchTilesAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await StudioHomeMerchTilesAPITidal.getResource()
/// ```
public enum StudioHomeMerchTilesAPITidal {


	/**
     Get single studioHomeMerchTile.
     
     - returns: StudioHomeMerchTilesSingleResourceDataDocument
     */
	public static func studioHomeMerchTilesIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> StudioHomeMerchTilesSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			StudioHomeMerchTilesAPI.studioHomeMerchTilesIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage)
		}
	}


	/**
     Get items relationship (\&quot;to-many\&quot;).
     
     - returns: StudioHomeMerchTilesItemsMultiRelationshipDataDocument
     */
	public static func studioHomeMerchTilesIdRelationshipsItemsGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> StudioHomeMerchTilesItemsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			StudioHomeMerchTilesAPI.studioHomeMerchTilesIdRelationshipsItemsGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get squareConnection relationship (\&quot;to-one\&quot;).
     
     - returns: StudioHomeMerchTilesSquareConnectionSingleRelationshipDataDocument
     */
	public static func studioHomeMerchTilesIdRelationshipsSquareConnectionGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> StudioHomeMerchTilesSquareConnectionSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			StudioHomeMerchTilesAPI.studioHomeMerchTilesIdRelationshipsSquareConnectionGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage)
		}
	}
}
