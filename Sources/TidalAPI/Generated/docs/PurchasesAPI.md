# PurchasesAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**purchasesGet**](PurchasesAPI.md#purchasesget) | **GET** /purchases | Get multiple purchases.
[**purchasesIdRelationshipsOwnersGet**](PurchasesAPI.md#purchasesidrelationshipsownersget) | **GET** /purchases/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
[**purchasesIdRelationshipsSubjectGet**](PurchasesAPI.md#purchasesidrelationshipssubjectget) | **GET** /purchases/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).


# **purchasesGet**
```swift
    open class func purchasesGet(filterOwnersId: [String], filterSubjectType: [FilterSubjectType_purchasesGet], include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> PurchasesMultiResourceDataDocument
```

Get multiple purchases.

Retrieves multiple purchases by available filters, or without if applicable.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let filterOwnersId = ["inner_example"] // [String] | User id. Also accepts `me`.
let filterSubjectType = ["filterSubjectType_example"] // [String] | The type of purchased content (e.g. `albums`)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: owners, subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: owners, subject (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: subject (optional)

// Get multiple purchases.
do {
    let response = try await PurchasesAPI.purchasesGet(filterOwnersId: filterOwnersId, filterSubjectType: filterSubjectType, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **filterOwnersId** | [**[String]**](String.md) | User id. Also accepts &#x60;me&#x60;. | 
 **filterSubjectType** | [**[String]**](String.md) | The type of purchased content (e.g. &#x60;albums&#x60;) | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: owners, subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: owners, subject | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: subject | [optional] 

### Return type

[**PurchasesMultiResourceDataDocument**](PurchasesMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **purchasesIdRelationshipsOwnersGet**
```swift
    open class func purchasesIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> PurchasesOwnersMultiRelationshipDataDocument
```

Get owners relationship (\"to-many\").

Retrieves owners relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Purchase id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: owners (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included owners resources without related content. (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)

// Get owners relationship (\"to-many\").
do {
    let response = try await PurchasesAPI.purchasesIdRelationshipsOwnersGet(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Purchase id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: owners | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included owners resources without related content. | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 

### Return type

[**PurchasesOwnersMultiRelationshipDataDocument**](PurchasesOwnersMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **purchasesIdRelationshipsSubjectGet**
```swift
    open class func purchasesIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> PurchasesSubjectSingleRelationshipDataDocument
```

Get subject relationship (\"to-one\").

Retrieves subject relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Purchase id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included subject resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: subject (optional)

// Get subject relationship (\"to-one\").
do {
    let response = try await PurchasesAPI.purchasesIdRelationshipsSubjectGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Purchase id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included subject resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: subject | [optional] 

### Return type

[**PurchasesSubjectSingleRelationshipDataDocument**](PurchasesSubjectSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

