import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `SharesAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await SharesAPITidal.getResource()
/// ```
public enum SharesAPITidal {


	/**
     Get multiple shares.
     
     - returns: SharesMultiResourceDataDocument
     */
	public static func sharesGet(filterCode: [String]? = nil, filterSelfAppliesTo: String? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> SharesMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			SharesAPI.sharesGetWithRequestBuilder(filterCode: filterCode, filterSelfAppliesTo: filterSelfAppliesTo, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}


	/**
     Delete single share.
     
     - returns: MutationResponseDocument
     */
	public static func sharesIdDelete(id: String, idempotencyKey: String? = nil, revokeGrants: Bool? = nil) async throws -> MutationResponseDocument {
		return try await RequestHelper.createRequest {
			SharesAPI.sharesIdDeleteWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, revokeGrants: revokeGrants)
		}
	}


	/**
     Get single share.
     
     - returns: SharesSingleResourceDataDocument
     */
	public static func sharesIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> SharesSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			SharesAPI.sharesIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Update single share.
     
     - returns: SharesUpdateSingleResourceDataDocument
     */
	public static func sharesIdPatch(id: String, idempotencyKey: String? = nil, sharesUpdateOperationPayload: SharesUpdateOperationPayload? = nil) async throws -> SharesUpdateSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			SharesAPI.sharesIdPatchWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, sharesUpdateOperationPayload: sharesUpdateOperationPayload)
		}
	}


	/**
     Get owners relationship (\&quot;to-many\&quot;).
     
     - returns: SharesOwnersMultiRelationshipDataDocument
     */
	public static func sharesIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> SharesOwnersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			SharesAPI.sharesIdRelationshipsOwnersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get sharedResources relationship (\&quot;to-many\&quot;).
     
     - returns: SharesSharedResourcesMultiRelationshipDataDocument
     */
	public static func sharesIdRelationshipsSharedResourcesGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> SharesSharedResourcesMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			SharesAPI.sharesIdRelationshipsSharedResourcesGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}


	/**
     Create single share.
     
     - returns: SharesCreateSingleResourceDataDocument
     */
	public static func sharesPost(idempotencyKey: String? = nil, sharesCreateOperationPayload: SharesCreateOperationPayload? = nil) async throws -> SharesCreateSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			SharesAPI.sharesPostWithRequestBuilder(idempotencyKey: idempotencyKey, sharesCreateOperationPayload: sharesCreateOperationPayload)
		}
	}
}
