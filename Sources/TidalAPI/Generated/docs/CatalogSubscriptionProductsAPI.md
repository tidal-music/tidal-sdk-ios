# CatalogSubscriptionProductsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**catalogSubscriptionProductsGet**](CatalogSubscriptionProductsAPI.md#catalogsubscriptionproductsget) | **GET** /catalogSubscriptionProducts | Get multiple catalogSubscriptionProducts.
[**catalogSubscriptionProductsIdRelationshipsPriceConfigurationsGet**](CatalogSubscriptionProductsAPI.md#catalogsubscriptionproductsidrelationshipspriceconfigurationsget) | **GET** /catalogSubscriptionProducts/{id}/relationships/priceConfigurations | Get priceConfigurations relationship (\&quot;to-many\&quot;).


# **catalogSubscriptionProductsGet**
```swift
    open class func catalogSubscriptionProductsGet(countryCode: String, include: [String]? = nil, includeLinkage: [IncludeLinkage_catalogSubscriptionProductsGet]? = nil) async throws -> CatalogSubscriptionProductsMultiResourceDataDocument
```

Get multiple catalogSubscriptionProducts.

Retrieves multiple catalogSubscriptionProducts by available filters, or without if applicable.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let countryCode = "countryCode_example" // String | Market whose catalog subscriptions are requested.
let include = ["inner_example"] // [String] | Include related resources. Available relationships: priceConfigurations (optional)
let includeLinkage = ["includeLinkage_example"] // [String] | Comma-separated direct relationships to return as linkage only, without related content. (optional)

// Get multiple catalogSubscriptionProducts.
do {
    let response = try await CatalogSubscriptionProductsAPI.catalogSubscriptionProductsGet(countryCode: countryCode, include: include, includeLinkage: includeLinkage)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **countryCode** | **String** | Market whose catalog subscriptions are requested. | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: priceConfigurations | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Comma-separated direct relationships to return as linkage only, without related content. | [optional] 

### Return type

[**CatalogSubscriptionProductsMultiResourceDataDocument**](CatalogSubscriptionProductsMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **catalogSubscriptionProductsIdRelationshipsPriceConfigurationsGet**
```swift
    open class func catalogSubscriptionProductsIdRelationshipsPriceConfigurationsGet(countryCode: String, id: String, include: [String]? = nil, pageCursor: String? = nil) async throws -> CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipDataDocument
```

Get priceConfigurations relationship (\"to-many\").

Retrieves priceConfigurations relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let countryCode = "countryCode_example" // String | Market whose catalog subscriptions are requested.
let id = "id_example" // String | Catalog subscription product identifier
let include = ["inner_example"] // [String] | Include related resources. Available relationships: priceConfigurations (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)

// Get priceConfigurations relationship (\"to-many\").
do {
    let response = try await CatalogSubscriptionProductsAPI.catalogSubscriptionProductsIdRelationshipsPriceConfigurationsGet(countryCode: countryCode, id: id, include: include, pageCursor: pageCursor)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **countryCode** | **String** | Market whose catalog subscriptions are requested. | 
 **id** | **String** | Catalog subscription product identifier | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: priceConfigurations | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 

### Return type

[**CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipDataDocument**](CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

