import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `ArtistSalesStatisticsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await ArtistSalesStatisticsAPITidal.getResource()
/// ```
public enum ArtistSalesStatisticsAPITidal {


	/**
     Get multiple artistSalesStatistics.
     
     - returns: ArtistSalesStatisticsMultiResourceDataDocument
     */
	public static func artistSalesStatisticsGet(filterArtistId: [String], include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ArtistSalesStatisticsMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			ArtistSalesStatisticsAPI.artistSalesStatisticsGetWithRequestBuilder(filterArtistId: filterArtistId, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get artist relationship (\&quot;to-one\&quot;).
     
     - returns: ArtistSalesStatisticsArtistSingleRelationshipDataDocument
     */
	public static func artistSalesStatisticsIdRelationshipsArtistGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ArtistSalesStatisticsArtistSingleRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ArtistSalesStatisticsAPI.artistSalesStatisticsIdRelationshipsArtistGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
		}
	}


	/**
     Get topSellers relationship (\&quot;to-many\&quot;).
     
     - returns: ArtistSalesStatisticsTopSellersMultiRelationshipDataDocument
     */
	public static func artistSalesStatisticsIdRelationshipsTopSellersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> ArtistSalesStatisticsTopSellersMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			ArtistSalesStatisticsAPI.artistSalesStatisticsIdRelationshipsTopSellersGetWithRequestBuilder(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
		}
	}
}
