import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `CollaborationInvitesAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await CollaborationInvitesAPITidal.getResource()
/// ```
public enum CollaborationInvitesAPITidal {


	/**
     Get multiple collaborationInvites.
     
     - returns: CollaborationInvitesMultiResourceDataDocument
     */
	public static func collaborationInvitesGet(filterCode: [String], include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> CollaborationInvitesMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			CollaborationInvitesAPI.collaborationInvitesGetWithRequestBuilder(filterCode: filterCode, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Delete single collaborationInvite.
     
     - returns: MutationResponseDocument
     */
	public static func collaborationInvitesIdDelete(id: String, idempotencyKey: String? = nil) async throws -> MutationResponseDocument {
		return try await RequestHelper.createRequest {
			CollaborationInvitesAPI.collaborationInvitesIdDeleteWithRequestBuilder(id: id, idempotencyKey: idempotencyKey)
		}
	}


	/**
     Get single collaborationInvite.
     
     - returns: CollaborationInvitesSingleResourceDataDocument
     */
	public static func collaborationInvitesIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> CollaborationInvitesSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			CollaborationInvitesAPI.collaborationInvitesIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get owners relationship (\&quot;to-many\&quot;).
     
     - returns: CollaborationInvitesOwnersMultiRelationshipDataDocument
     */
	public static func collaborationInvitesIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> CollaborationInvitesOwnersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			CollaborationInvitesAPI.collaborationInvitesIdRelationshipsOwnersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get subject relationship (\&quot;to-one\&quot;).
     
     - returns: CollaborationInvitesSubjectSingleRelationshipDataDocument
     */
	public static func collaborationInvitesIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> CollaborationInvitesSubjectSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			CollaborationInvitesAPI.collaborationInvitesIdRelationshipsSubjectGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Create single collaborationInvite.
     
     - returns: CollaborationInvitesCreateSingleResourceDataDocument
     */
	public static func collaborationInvitesPost(idempotencyKey: String? = nil, collaborationInvitesCreateOperationPayload: CollaborationInvitesCreateOperationPayload? = nil) async throws -> CollaborationInvitesCreateSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			CollaborationInvitesAPI.collaborationInvitesPostWithRequestBuilder(idempotencyKey: idempotencyKey, collaborationInvitesCreateOperationPayload: collaborationInvitesCreateOperationPayload)
		}
	}
}
