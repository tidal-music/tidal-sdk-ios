import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `ViewerContextsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await ViewerContextsAPITidal.getResource()
/// ```
public enum ViewerContextsAPITidal {


	/**
     Get multiple viewerContexts.
     
     - returns: ViewerContextsMultiResourceDataDocument
     */
	public static func viewerContextsGet(filterSubject: [String], include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ViewerContextsMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			ViewerContextsAPI.viewerContextsGetWithRequestBuilder(filterSubject: filterSubject, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get single viewerContext.
     
     - returns: ViewerContextsSingleResourceDataDocument
     */
	public static func viewerContextsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ViewerContextsSingleResourceDataDocument {
		return try await RequestHelper.createRequest {
			ViewerContextsAPI.viewerContextsIdGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get comments relationship (\&quot;to-many\&quot;).
     
     - returns: ViewerContextsCommentsMultiRelationshipDataDocument
     */
	public static func viewerContextsIdRelationshipsCommentsGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> ViewerContextsCommentsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ViewerContextsAPI.viewerContextsIdRelationshipsCommentsGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}


	/**
     Get reactions relationship (\&quot;to-many\&quot;).
     
     - returns: ViewerContextsReactionsMultiRelationshipDataDocument
     */
	public static func viewerContextsIdRelationshipsReactionsGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> ViewerContextsReactionsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ViewerContextsAPI.viewerContextsIdRelationshipsReactionsGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}


	/**
     Get subject relationship (\&quot;to-one\&quot;).
     
     - returns: ViewerContextsSubjectSingleRelationshipDataDocument
     */
	public static func viewerContextsIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ViewerContextsSubjectSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ViewerContextsAPI.viewerContextsIdRelationshipsSubjectGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get viewer relationship (\&quot;to-one\&quot;).
     
     - returns: ViewerContextsViewerSingleRelationshipDataDocument
     */
	public static func viewerContextsIdRelationshipsViewerGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ViewerContextsViewerSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ViewerContextsAPI.viewerContextsIdRelationshipsViewerGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}
}
