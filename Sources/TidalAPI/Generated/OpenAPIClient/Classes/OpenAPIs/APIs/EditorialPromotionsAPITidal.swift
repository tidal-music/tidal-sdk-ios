import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `EditorialPromotionsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await EditorialPromotionsAPITidal.getResource()
/// ```
public enum EditorialPromotionsAPITidal {


	/**
     Get coverArt relationship (\&quot;to-many\&quot;).
     
     - returns: EditorialPromotionsCoverArtMultiRelationshipDataDocument
     */
	public static func editorialPromotionsIdRelationshipsCoverArtGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> EditorialPromotionsCoverArtMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			EditorialPromotionsAPI.editorialPromotionsIdRelationshipsCoverArtGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get subject relationship (\&quot;to-one\&quot;).
     
     - returns: EditorialPromotionsSubjectSingleRelationshipDataDocument
     */
	public static func editorialPromotionsIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> EditorialPromotionsSubjectSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			EditorialPromotionsAPI.editorialPromotionsIdRelationshipsSubjectGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}
}
