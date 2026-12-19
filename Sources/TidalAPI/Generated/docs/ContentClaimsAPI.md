# ContentClaimsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**contentClaimsGet**](ContentClaimsAPI.md#contentclaimsget) | **GET** /contentClaims | Get multiple contentClaims.
[**contentClaimsIdGet**](ContentClaimsAPI.md#contentclaimsidget) | **GET** /contentClaims/{id} | Get single contentClaim.
[**contentClaimsIdRelationshipsClaimedResourceGet**](ContentClaimsAPI.md#contentclaimsidrelationshipsclaimedresourceget) | **GET** /contentClaims/{id}/relationships/claimedResource | Get claimedResource relationship (\&quot;to-one\&quot;).
[**contentClaimsIdRelationshipsClaimingArtistGet**](ContentClaimsAPI.md#contentclaimsidrelationshipsclaimingartistget) | **GET** /contentClaims/{id}/relationships/claimingArtist | Get claimingArtist relationship (\&quot;to-one\&quot;).
[**contentClaimsIdRelationshipsOwnersGet**](ContentClaimsAPI.md#contentclaimsidrelationshipsownersget) | **GET** /contentClaims/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
[**contentClaimsPost**](ContentClaimsAPI.md#contentclaimspost) | **POST** /contentClaims | Create single contentClaim.


# **contentClaimsGet**
```swift
    open class func contentClaimsGet(filterOwnersId: [String], include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ContentClaimsMultiResourceDataDocument
```

Get multiple contentClaims.

Retrieves multiple contentClaims by available filters, or without if applicable.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let filterOwnersId = ["inner_example"] // [String] | User id. Also accepts `me`.
let include = ["inner_example"] // [String] | Include related resources. Available relationships: claimedResource, claimingArtist, owners (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: claimedResource, claimingArtist, owners (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: claimedResource (optional)

// Get multiple contentClaims.
do {
    let response = try await ContentClaimsAPI.contentClaimsGet(filterOwnersId: filterOwnersId, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **filterOwnersId** | [**[String]**](String.md) | User id. Also accepts &#x60;me&#x60;. | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: claimedResource, claimingArtist, owners | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: claimedResource, claimingArtist, owners | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: claimedResource | [optional] 

### Return type

[**ContentClaimsMultiResourceDataDocument**](ContentClaimsMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **contentClaimsIdGet**
```swift
    open class func contentClaimsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ContentClaimsSingleResourceDataDocument
```

Get single contentClaim.

Retrieves single contentClaim by id.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Content claim id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: claimedResource, claimingArtist, owners (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: claimedResource, claimingArtist, owners (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: claimedResource (optional)

// Get single contentClaim.
do {
    let response = try await ContentClaimsAPI.contentClaimsIdGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Content claim id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: claimedResource, claimingArtist, owners | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: claimedResource, claimingArtist, owners | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: claimedResource | [optional] 

### Return type

[**ContentClaimsSingleResourceDataDocument**](ContentClaimsSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **contentClaimsIdRelationshipsClaimedResourceGet**
```swift
    open class func contentClaimsIdRelationshipsClaimedResourceGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ContentClaimsClaimedResourceSingleRelationshipDataDocument
```

Get claimedResource relationship (\"to-one\").

Retrieves claimedResource relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Content claim id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: claimedResource (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included claimedResource resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: claimedResource (optional)

// Get claimedResource relationship (\"to-one\").
do {
    let response = try await ContentClaimsAPI.contentClaimsIdRelationshipsClaimedResourceGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Content claim id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: claimedResource | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included claimedResource resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: claimedResource | [optional] 

### Return type

[**ContentClaimsClaimedResourceSingleRelationshipDataDocument**](ContentClaimsClaimedResourceSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **contentClaimsIdRelationshipsClaimingArtistGet**
```swift
    open class func contentClaimsIdRelationshipsClaimingArtistGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ContentClaimsClaimingArtistSingleRelationshipDataDocument
```

Get claimingArtist relationship (\"to-one\").

Retrieves claimingArtist relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Content claim id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: claimingArtist (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included claimingArtist resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: claimingArtist.albums (optional)

// Get claimingArtist relationship (\"to-one\").
do {
    let response = try await ContentClaimsAPI.contentClaimsIdRelationshipsClaimingArtistGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Content claim id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: claimingArtist | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included claimingArtist resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: claimingArtist.albums | [optional] 

### Return type

[**ContentClaimsClaimingArtistSingleRelationshipDataDocument**](ContentClaimsClaimingArtistSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **contentClaimsIdRelationshipsOwnersGet**
```swift
    open class func contentClaimsIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> ContentClaimsOwnersMultiRelationshipDataDocument
```

Get owners relationship (\"to-many\").

Retrieves owners relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Content claim id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: owners (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included owners resources without related content. (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)

// Get owners relationship (\"to-many\").
do {
    let response = try await ContentClaimsAPI.contentClaimsIdRelationshipsOwnersGet(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Content claim id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: owners | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included owners resources without related content. | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 

### Return type

[**ContentClaimsOwnersMultiRelationshipDataDocument**](ContentClaimsOwnersMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **contentClaimsPost**
```swift
    open class func contentClaimsPost(idempotencyKey: String? = nil, contentClaimsCreateOperationPayload: ContentClaimsCreateOperationPayload? = nil) async throws -> ContentClaimsCreateSingleResourceDataDocument
```

Create single contentClaim.

Creates a new contentClaim.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)
let contentClaimsCreateOperationPayload = ContentClaimsCreateOperation_Payload(data: ContentClaimsCreateOperation_Payload_Data(attributes: ContentClaimsCreateOperation_Payload_Data_Attributes(assertion: "assertion_example"), relationships: ContentClaimsCreateOperation_Payload_Data_Relationships(claimedResource: ContentClaimsCreateOperation_Payload_Data_Relationships_ClaimedResource(data: ContentClaimsCreateOperation_Payload_Data_Relationships_ClaimedResource_Data(id: "id_example", type: "type_example")), claimingArtist: ContentClaimsCreateOperation_Payload_Data_Relationships_ClaimingArtist(data: ContentClaimsCreateOperation_Payload_Data_Relationships_ClaimingArtist_Data(id: "id_example", type: "type_example"))), type: "type_example")) // ContentClaimsCreateOperationPayload |  (optional)

// Create single contentClaim.
do {
    let response = try await ContentClaimsAPI.contentClaimsPost(idempotencyKey: idempotencyKey, contentClaimsCreateOperationPayload: contentClaimsCreateOperationPayload)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 
 **contentClaimsCreateOperationPayload** | [**ContentClaimsCreateOperationPayload**](ContentClaimsCreateOperationPayload.md) |  | [optional] 

### Return type

[**ContentClaimsCreateSingleResourceDataDocument**](ContentClaimsCreateSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: application/vnd.api+json
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

