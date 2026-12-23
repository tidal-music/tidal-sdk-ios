# SearchSuggestionsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**searchSuggestionsGet**](SearchSuggestionsAPI.md#searchsuggestionsget) | **GET** /searchSuggestions | Get search suggestions by query.
[**searchSuggestionsIdRelationshipsDirectHitsGet**](SearchSuggestionsAPI.md#searchsuggestionsidrelationshipsdirecthitsget) | **GET** /searchSuggestions/{id}/relationships/directHits | Get directHits relationship (\&quot;to-many\&quot;).
[**searchSuggestionsIdRelationshipsHistoryGet**](SearchSuggestionsAPI.md#searchsuggestionsidrelationshipshistoryget) | **GET** /searchSuggestions/{id}/relationships/history | Get history relationship (\&quot;to-many\&quot;).


# **searchSuggestionsGet**
```swift
    open class func searchSuggestionsGet(filterQuery: String, countryCode: String? = nil, explicitFilter: ExplicitFilter_searchSuggestionsGet? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> SearchSuggestionsMultiResourceDataDocument
```

Get search suggestions by query.

Searches for a query and returns a collection containing exactly one search suggestions resource.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let filterQuery = "filterQuery_example" // String | Search query (e.g. `hello`)
let countryCode = "countryCode_example" // String | ISO 3166-1 alpha-2 country code (optional)
let explicitFilter = "explicitFilter_example" // String | Explicit filter. Valid values: INCLUDE or EXCLUDE (optional) (default to .include)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: directHits, history (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: directHits, history (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: directHits (optional)

// Get search suggestions by query.
do {
    let response = try await SearchSuggestionsAPI.searchSuggestionsGet(filterQuery: filterQuery, countryCode: countryCode, explicitFilter: explicitFilter, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **filterQuery** | **String** | Search query (e.g. &#x60;hello&#x60;) | 
 **countryCode** | **String** | ISO 3166-1 alpha-2 country code | [optional] 
 **explicitFilter** | **String** | Explicit filter. Valid values: INCLUDE or EXCLUDE | [optional] [default to .include]
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: directHits, history | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: directHits, history | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: directHits | [optional] 

### Return type

[**SearchSuggestionsMultiResourceDataDocument**](SearchSuggestionsMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchSuggestionsIdRelationshipsDirectHitsGet**
```swift
    open class func searchSuggestionsIdRelationshipsDirectHitsGet(id: String, countryCode: String? = nil, explicitFilter: ExplicitFilter_searchSuggestionsIdRelationshipsDirectHitsGet? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> SearchSuggestionsDirectHitsMultiRelationshipDataDocument
```

Get directHits relationship (\"to-many\").

Retrieves directHits relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | An opaque search suggestions identifier
let countryCode = "countryCode_example" // String | ISO 3166-1 alpha-2 country code (optional)
let explicitFilter = "explicitFilter_example" // String | Explicit filter. Valid values: INCLUDE or EXCLUDE (optional) (default to .include)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: directHits (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included directHits resources without related content. (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: directHits (optional)

// Get directHits relationship (\"to-many\").
do {
    let response = try await SearchSuggestionsAPI.searchSuggestionsIdRelationshipsDirectHitsGet(id: id, countryCode: countryCode, explicitFilter: explicitFilter, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | An opaque search suggestions identifier | 
 **countryCode** | **String** | ISO 3166-1 alpha-2 country code | [optional] 
 **explicitFilter** | **String** | Explicit filter. Valid values: INCLUDE or EXCLUDE | [optional] [default to .include]
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: directHits | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included directHits resources without related content. | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: directHits | [optional] 

### Return type

[**SearchSuggestionsDirectHitsMultiRelationshipDataDocument**](SearchSuggestionsDirectHitsMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchSuggestionsIdRelationshipsHistoryGet**
```swift
    open class func searchSuggestionsIdRelationshipsHistoryGet(id: String, countryCode: String? = nil, explicitFilter: ExplicitFilter_searchSuggestionsIdRelationshipsHistoryGet? = nil, include: [String]? = nil, pageCursor: String? = nil) async throws -> SearchSuggestionsHistoryMultiRelationshipDataDocument
```

Get history relationship (\"to-many\").

Retrieves history relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | An opaque search suggestions identifier
let countryCode = "countryCode_example" // String | ISO 3166-1 alpha-2 country code (optional)
let explicitFilter = "explicitFilter_example" // String | Explicit filter. Valid values: INCLUDE or EXCLUDE (optional) (default to .include)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: history (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)

// Get history relationship (\"to-many\").
do {
    let response = try await SearchSuggestionsAPI.searchSuggestionsIdRelationshipsHistoryGet(id: id, countryCode: countryCode, explicitFilter: explicitFilter, include: include, pageCursor: pageCursor)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | An opaque search suggestions identifier | 
 **countryCode** | **String** | ISO 3166-1 alpha-2 country code | [optional] 
 **explicitFilter** | **String** | Explicit filter. Valid values: INCLUDE or EXCLUDE | [optional] [default to .include]
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: history | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 

### Return type

[**SearchSuggestionsHistoryMultiRelationshipDataDocument**](SearchSuggestionsHistoryMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

