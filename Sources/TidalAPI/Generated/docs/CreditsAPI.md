# CreditsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**creditsIdGet**](CreditsAPI.md#creditsidget) | **GET** /credits/{id} | Get single credit.
[**creditsIdRelationshipsArtistGet**](CreditsAPI.md#creditsidrelationshipsartistget) | **GET** /credits/{id}/relationships/artist | Get artist relationship (\&quot;to-one\&quot;).
[**creditsIdRelationshipsCategoryGet**](CreditsAPI.md#creditsidrelationshipscategoryget) | **GET** /credits/{id}/relationships/category | Get category relationship (\&quot;to-one\&quot;).


# **creditsIdGet**
```swift
    open class func creditsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> CreditsSingleResourceDataDocument
```

Get single credit.

Retrieves single credit by id.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Credit id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: artist, category (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: artist, category (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: artist.albums (optional)

// Get single credit.
do {
    let response = try await CreditsAPI.creditsIdGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Credit id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: artist, category | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: artist, category | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: artist.albums | [optional] 

### Return type

[**CreditsSingleResourceDataDocument**](CreditsSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **creditsIdRelationshipsArtistGet**
```swift
    open class func creditsIdRelationshipsArtistGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> CreditsArtistSingleRelationshipDataDocument
```

Get artist relationship (\"to-one\").

Retrieves artist relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Credit id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: artist (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included artist resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: artist.albums (optional)

// Get artist relationship (\"to-one\").
do {
    let response = try await CreditsAPI.creditsIdRelationshipsArtistGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Credit id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: artist | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included artist resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: artist.albums | [optional] 

### Return type

[**CreditsArtistSingleRelationshipDataDocument**](CreditsArtistSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **creditsIdRelationshipsCategoryGet**
```swift
    open class func creditsIdRelationshipsCategoryGet(id: String, include: [String]? = nil) async throws -> CreditsCategorySingleRelationshipDataDocument
```

Get category relationship (\"to-one\").

Retrieves category relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Credit id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: category (optional)

// Get category relationship (\"to-one\").
do {
    let response = try await CreditsAPI.creditsIdRelationshipsCategoryGet(id: id, include: include)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Credit id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: category | [optional] 

### Return type

[**CreditsCategorySingleRelationshipDataDocument**](CreditsCategorySingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

