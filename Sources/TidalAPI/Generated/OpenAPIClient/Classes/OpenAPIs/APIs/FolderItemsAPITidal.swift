import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `FolderItemsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await FolderItemsAPITidal.getResource()
/// ```
public enum FolderItemsAPITidal {


	/**
     Get multiple folderItems.
     
     - returns: FolderItemsMultiResourceDataDocument
     */
	public static func folderItemsGet(filterParentId: String? = nil, filterParentIsRoot: String? = nil, filterParentOwnersId: String? = nil, filterSelfMatchesQuery: String? = nil, filterSubjectAlbumsPublished: String? = nil, filterSubjectOwnersId: String? = nil, filterSubjectOwnersIdNe: String? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> FolderItemsMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsGetWithRequestBuilder(filterParentId: filterParentId, filterParentIsRoot: filterParentIsRoot, filterParentOwnersId: filterParentOwnersId, filterSelfMatchesQuery: filterSelfMatchesQuery, filterSubjectAlbumsPublished: filterSubjectAlbumsPublished, filterSubjectOwnersId: filterSubjectOwnersId, filterSubjectOwnersIdNe: filterSubjectOwnersIdNe, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia, shareCode: shareCode)
		}
	}


	/**
     Delete single folderItem.
     
     - returns: MutationResponseDocument
     */
	public static func folderItemsIdDelete(id: String, idempotencyKey: String? = nil, shareCode: String? = nil) async throws -> MutationResponseDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdDeleteWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, shareCode: shareCode)
		}
	}


	/**
     Get single folderItem.
     
     - returns: FolderItemsSingleResourceDataDocument
     */
	public static func folderItemsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> FolderItemsSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
		}
	}


	/**
     Get breadcrumb relationship (\&quot;to-many\&quot;).
     
     - returns: FolderItemsBreadcrumbMultiRelationshipDataDocument
     */
	public static func folderItemsIdRelationshipsBreadcrumbGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> FolderItemsBreadcrumbMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdRelationshipsBreadcrumbGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia, shareCode: shareCode)
		}
	}


	/**
     Get owners relationship (\&quot;to-many\&quot;).
     
     - returns: FolderItemsOwnersMultiRelationshipDataDocument
     */
	public static func folderItemsIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, shareCode: String? = nil) async throws -> FolderItemsOwnersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdRelationshipsOwnersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, shareCode: shareCode)
		}
	}


	/**
     Get parent relationship (\&quot;to-one\&quot;).
     
     - returns: FolderItemsParentSingleRelationshipDataDocument
     */
	public static func folderItemsIdRelationshipsParentGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> FolderItemsParentSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdRelationshipsParentGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
		}
	}


	/**
     Update parent relationship (\&quot;to-one\&quot;).
     
     - returns: FolderItemsParentUpdateSingleRelationshipDataDocument
     */
	public static func folderItemsIdRelationshipsParentPatch(id: String, idempotencyKey: String? = nil, shareCode: String? = nil, folderItemsParentRelationshipUpdateOperationPayload: FolderItemsParentRelationshipUpdateOperationPayload? = nil) async throws -> FolderItemsParentUpdateSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdRelationshipsParentPatchWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, shareCode: shareCode, folderItemsParentRelationshipUpdateOperationPayload: folderItemsParentRelationshipUpdateOperationPayload)
		}
	}


	/**
     Get sharingSummary relationship (\&quot;to-one\&quot;).
     
     - returns: FolderItemsSharingSummarySingleRelationshipDataDocument
     */
	public static func folderItemsIdRelationshipsSharingSummaryGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> FolderItemsSharingSummarySingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdRelationshipsSharingSummaryGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
		}
	}


	/**
     Get subject relationship (\&quot;to-one\&quot;).
     
     - returns: FolderItemsSubjectSingleRelationshipDataDocument
     */
	public static func folderItemsIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> FolderItemsSubjectSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsIdRelationshipsSubjectGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
		}
	}


	/**
     Create single folderItem.
     
     - returns: FolderItemsCreateSingleResourceDataDocument
     */
	public static func folderItemsPost(idempotencyKey: String? = nil, folderItemsCreateOperationPayload: FolderItemsCreateOperationPayload? = nil) async throws -> FolderItemsCreateSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			FolderItemsAPI.folderItemsPostWithRequestBuilder(idempotencyKey: idempotencyKey, folderItemsCreateOperationPayload: folderItemsCreateOperationPayload)
		}
	}
}
