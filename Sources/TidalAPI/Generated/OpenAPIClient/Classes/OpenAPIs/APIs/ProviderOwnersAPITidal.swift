import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `ProviderOwnersAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await ProviderOwnersAPITidal.getResource()
/// ```
public enum ProviderOwnersAPITidal {


	/**
     Get multiple providerOwners.
     
     - returns: ProviderOwnersMultiResourceDataDocument
     */
	public static func providerOwnersGet(filterOwnersId: [String], include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> ProviderOwnersMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			ProviderOwnersAPI.providerOwnersGetWithRequestBuilder(filterOwnersId: filterOwnersId, include: include, includeLinkage: includeLinkage)
		}
	}


	/**
     Get owners relationship (\&quot;to-many\&quot;).
     
     - returns: ProviderOwnersOwnersMultiRelationshipDataDocument
     */
	public static func providerOwnersIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> ProviderOwnersOwnersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ProviderOwnersAPI.providerOwnersIdRelationshipsOwnersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get provider relationship (\&quot;to-one\&quot;).
     
     - returns: ProviderOwnersProviderSingleRelationshipDataDocument
     */
	public static func providerOwnersIdRelationshipsProviderGet(id: String, include: [String]? = nil) async throws -> ProviderOwnersProviderSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ProviderOwnersAPI.providerOwnersIdRelationshipsProviderGetWithRequestBuilder(id: id, include: include)
		}
	}
}
