import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `LyricsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await LyricsAPITidal.getResource()
/// ```
public enum LyricsAPITidal {


	/**
     Delete single lyric.
     
     - returns: MutationResponseDocument
     */
	public static func lyricsIdDelete(id: String, idempotencyKey: String? = nil) async throws -> MutationResponseDocument {
		return try await RequestHelper.createRequest {
			LyricsAPI.lyricsIdDeleteWithRequestBuilder(id: id, idempotencyKey: idempotencyKey)
		}
	}


	/**
     Get single lyric.
     
     - returns: LyricsSingleResourceDataDocument
     */
	public static func lyricsIdGet(id: String, countryCode: String? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> LyricsSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			LyricsAPI.lyricsIdGetWithRequestBuilder(id: id, countryCode: countryCode, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Update single lyric.
     
     - returns: MutationResponseDocument
     */
	public static func lyricsIdPatch(id: String, idempotencyKey: String? = nil, lyricsUpdateOperationPayload: LyricsUpdateOperationPayload? = nil) async throws -> MutationResponseDocument {
		return try await RequestHelper.createRequest {
			LyricsAPI.lyricsIdPatchWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, lyricsUpdateOperationPayload: lyricsUpdateOperationPayload)
		}
	}


	/**
     Get owners relationship (\&quot;to-many\&quot;).
     
     - returns: LyricsOwnersMultiRelationshipDataDocument
     */
	public static func lyricsIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> LyricsOwnersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			LyricsAPI.lyricsIdRelationshipsOwnersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
		}
	}


	/**
     Get track relationship (\&quot;to-one\&quot;).
     
     - returns: LyricsTrackSingleRelationshipDataDocument
     */
	public static func lyricsIdRelationshipsTrackGet(id: String, countryCode: String? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> LyricsTrackSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			LyricsAPI.lyricsIdRelationshipsTrackGetWithRequestBuilder(id: id, countryCode: countryCode, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Create single lyric.
     
     - returns: LyricsCreateSingleResourceDataDocument
     */
	public static func lyricsPost(idempotencyKey: String? = nil, lyricsCreateOperationPayload: LyricsCreateOperationPayload? = nil) async throws -> LyricsCreateSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			LyricsAPI.lyricsPostWithRequestBuilder(idempotencyKey: idempotencyKey, lyricsCreateOperationPayload: lyricsCreateOperationPayload)
		}
	}
}
