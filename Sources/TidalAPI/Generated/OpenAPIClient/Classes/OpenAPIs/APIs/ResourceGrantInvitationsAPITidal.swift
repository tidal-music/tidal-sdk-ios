import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `ResourceGrantInvitationsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await ResourceGrantInvitationsAPITidal.getResource()
/// ```
public enum ResourceGrantInvitationsAPITidal {


	/**
     Get multiple resourceGrantInvitations.
     
     - returns: ResourceGrantInvitationsMultiResourceDataDocument
     */
	public static func resourceGrantInvitationsGet(filterCode: String? = nil, filterSelfAppliesTo: String? = nil, filterSubject: String? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantInvitationsMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			ResourceGrantInvitationsAPI.resourceGrantInvitationsGetWithRequestBuilder(filterCode: filterCode, filterSelfAppliesTo: filterSelfAppliesTo, filterSubject: filterSubject, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}


	/**
     Delete single resourceGrantInvitation.
     
     - returns: MutationResponseDocument
     */
	public static func resourceGrantInvitationsIdDelete(id: String, idempotencyKey: String? = nil, revokeGrants: Bool? = nil) async throws -> MutationResponseDocument {
		return try await RequestHelper.createRequest {
			ResourceGrantInvitationsAPI.resourceGrantInvitationsIdDeleteWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, revokeGrants: revokeGrants)
		}
	}


	/**
     Get single resourceGrantInvitation.
     
     - returns: ResourceGrantInvitationsSingleResourceDataDocument
     */
	public static func resourceGrantInvitationsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantInvitationsSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			ResourceGrantInvitationsAPI.resourceGrantInvitationsIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get owners relationship (\&quot;to-many\&quot;).
     
     - returns: ResourceGrantInvitationsOwnersMultiRelationshipDataDocument
     */
	public static func resourceGrantInvitationsIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> ResourceGrantInvitationsOwnersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ResourceGrantInvitationsAPI.resourceGrantInvitationsIdRelationshipsOwnersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get previewGrant relationship (\&quot;to-one\&quot;).
     
     - returns: ResourceGrantInvitationsPreviewGrantSingleRelationshipDataDocument
     */
	public static func resourceGrantInvitationsIdRelationshipsPreviewGrantGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantInvitationsPreviewGrantSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ResourceGrantInvitationsAPI.resourceGrantInvitationsIdRelationshipsPreviewGrantGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get subject relationship (\&quot;to-one\&quot;).
     
     - returns: ResourceGrantInvitationsSubjectSingleRelationshipDataDocument
     */
	public static func resourceGrantInvitationsIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantInvitationsSubjectSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ResourceGrantInvitationsAPI.resourceGrantInvitationsIdRelationshipsSubjectGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Create single resourceGrantInvitation.
     
     - returns: ResourceGrantInvitationsCreateSingleResourceDataDocument
     */
	public static func resourceGrantInvitationsPost(idempotencyKey: String? = nil, resourceGrantInvitationsCreateOperationPayload: ResourceGrantInvitationsCreateOperationPayload? = nil) async throws -> ResourceGrantInvitationsCreateSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			ResourceGrantInvitationsAPI.resourceGrantInvitationsPostWithRequestBuilder(idempotencyKey: idempotencyKey, resourceGrantInvitationsCreateOperationPayload: resourceGrantInvitationsCreateOperationPayload)
		}
	}
}
