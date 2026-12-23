import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `UserDataExportsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await UserDataExportsAPITidal.getResource()
/// ```
public enum UserDataExportsAPITidal {


	/**
     Get multiple userDataExports.
     
     - returns: UserDataExportsMultiResourceDataDocument
     */
	public static func userDataExportsGet(filterOwnersId: [String], include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> UserDataExportsMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			UserDataExportsAPI.userDataExportsGetWithRequestBuilder(filterOwnersId: filterOwnersId, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get single userDataExport.
     
     - returns: UserDataExportsSingleResourceDataDocument
     */
	public static func userDataExportsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> UserDataExportsSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			UserDataExportsAPI.userDataExportsIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage)
		}
	}


	/**
     Get owners relationship (\&quot;to-many\&quot;).
     
     - returns: UserDataExportsOwnersMultiRelationshipDataDocument
     */
	public static func userDataExportsIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> UserDataExportsOwnersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			UserDataExportsAPI.userDataExportsIdRelationshipsOwnersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Create single userDataExport.
     
     - returns: UserDataExportsCreateSingleResourceDataDocument
     */
	public static func userDataExportsPost(idempotencyKey: String? = nil, userDataExportsCreateOperationPayload: UserDataExportsCreateOperationPayload? = nil) async throws -> UserDataExportsCreateSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			UserDataExportsAPI.userDataExportsPostWithRequestBuilder(idempotencyKey: idempotencyKey, userDataExportsCreateOperationPayload: userDataExportsCreateOperationPayload)
		}
	}
}
