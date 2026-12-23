import Foundation
#if canImport(AnyCodable)
import AnyCodable
#endif

/// This is a wrapper around `CatalogSubscriptionProductsAPI` that uses the injected credentialsprovider
/// from `OpenAPIClientAPI.credentialsProvider` to provide a convenience API.
///
/// Usage example:
/// ```swift
/// OpenAPIClientAPI.credentialsProvider = TidalAuth.shared
/// let dataDocument = try await CatalogSubscriptionProductsAPITidal.getResource()
/// ```
public enum CatalogSubscriptionProductsAPITidal {


	/**
     Get multiple catalogSubscriptionProducts.
     
     - returns: CatalogSubscriptionProductsMultiResourceDataDocument
     */
	public static func catalogSubscriptionProductsGet(countryCode: String, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> CatalogSubscriptionProductsMultiResourceDataDocument {
		return try await RequestHelper.createRequest {
			CatalogSubscriptionProductsAPI.catalogSubscriptionProductsGetWithRequestBuilder(countryCode: countryCode, include: include, includeLinkage: includeLinkage)
		}
	}


	/**
     Get priceConfigurations relationship (\&quot;to-many\&quot;).
     
     - returns: CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipDataDocument
     */
	public static func catalogSubscriptionProductsIdRelationshipsPriceConfigurationsGet(countryCode: String, id: String, include: [String]? = nil, pageCursor: String? = nil) async throws -> CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipDataDocument {
		return try await RequestHelper.createRequest {
			CatalogSubscriptionProductsAPI.catalogSubscriptionProductsIdRelationshipsPriceConfigurationsGetWithRequestBuilder(countryCode: countryCode, id: id, include: include, pageCursor: pageCursor)
		}
	}
}
