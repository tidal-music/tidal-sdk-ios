# ProviderProductInfosAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**providerProductInfosGet**](ProviderProductInfosAPI.md#providerproductinfosget) | **GET** /providerProductInfos | Get multiple providerProductInfos.
[**providerProductInfosIdRelationshipsProviderGet**](ProviderProductInfosAPI.md#providerproductinfosidrelationshipsproviderget) | **GET** /providerProductInfos/{id}/relationships/provider | Get provider relationship (\&quot;to-one\&quot;).
[**providerProductInfosIdRelationshipsSubjectGet**](ProviderProductInfosAPI.md#providerproductinfosidrelationshipssubjectget) | **GET** /providerProductInfos/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).


# **providerProductInfosGet**
```swift
    open class func providerProductInfosGet(filterProviderId: [String], countryCode: String? = nil, filterBarcodeId: [String]? = nil, filterGrid: [String]? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ProviderProductInfosMultiResourceDataDocument
```

Get multiple providerProductInfos.

Retrieves multiple providerProductInfos by available filters, or without if applicable.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let filterProviderId = ["inner_example"] // [String] | Content provider ID (e.g. `50`)
let countryCode = "countryCode_example" // String | ISO 3166-1 alpha-2 country code (optional)
let filterBarcodeId = ["inner_example"] // [String] | List of barcode IDs (EAN-13 or UPC-A) (e.g. `00602527336510`) (optional)
let filterGrid = ["inner_example"] // [String] | List of GRIDs (Global Release Identifier, ISO 7064) (e.g. `A10302B0013941653J`) (optional)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: provider, subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: provider, subject (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: subject (optional)

// Get multiple providerProductInfos.
do {
    let response = try await ProviderProductInfosAPI.providerProductInfosGet(filterProviderId: filterProviderId, countryCode: countryCode, filterBarcodeId: filterBarcodeId, filterGrid: filterGrid, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **filterProviderId** | [**[String]**](String.md) | Content provider ID (e.g. &#x60;50&#x60;) | 
 **countryCode** | **String** | ISO 3166-1 alpha-2 country code | [optional] 
 **filterBarcodeId** | [**[String]**](String.md) | List of barcode IDs (EAN-13 or UPC-A) (e.g. &#x60;00602527336510&#x60;) | [optional] 
 **filterGrid** | [**[String]**](String.md) | List of GRIDs (Global Release Identifier, ISO 7064) (e.g. &#x60;A10302B0013941653J&#x60;) | [optional] 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: provider, subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: provider, subject | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: subject | [optional] 

### Return type

[**ProviderProductInfosMultiResourceDataDocument**](ProviderProductInfosMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **providerProductInfosIdRelationshipsProviderGet**
```swift
    open class func providerProductInfosIdRelationshipsProviderGet(id: String, include: [String]? = nil) async throws -> ProviderProductInfosProviderSingleRelationshipDataDocument
```

Get provider relationship (\"to-one\").

Retrieves provider relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Provider product info id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: provider (optional)

// Get provider relationship (\"to-one\").
do {
    let response = try await ProviderProductInfosAPI.providerProductInfosIdRelationshipsProviderGet(id: id, include: include)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Provider product info id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: provider | [optional] 

### Return type

[**ProviderProductInfosProviderSingleRelationshipDataDocument**](ProviderProductInfosProviderSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **providerProductInfosIdRelationshipsSubjectGet**
```swift
    open class func providerProductInfosIdRelationshipsSubjectGet(id: String, countryCode: String? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ProviderProductInfosSubjectSingleRelationshipDataDocument
```

Get subject relationship (\"to-one\").

Retrieves subject relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Provider product info id
let countryCode = "countryCode_example" // String | ISO 3166-1 alpha-2 country code (optional)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included subject resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: subject (optional)

// Get subject relationship (\"to-one\").
do {
    let response = try await ProviderProductInfosAPI.providerProductInfosIdRelationshipsSubjectGet(id: id, countryCode: countryCode, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Provider product info id | 
 **countryCode** | **String** | ISO 3166-1 alpha-2 country code | [optional] 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included subject resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: subject | [optional] 

### Return type

[**ProviderProductInfosSubjectSingleRelationshipDataDocument**](ProviderProductInfosSubjectSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

