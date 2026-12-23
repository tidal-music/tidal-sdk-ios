# AcceptedTermsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptedTermsGet**](AcceptedTermsAPI.md#acceptedtermsget) | **GET** /acceptedTerms | Get multiple acceptedTerms.
[**acceptedTermsIdRelationshipsOwnersGet**](AcceptedTermsAPI.md#acceptedtermsidrelationshipsownersget) | **GET** /acceptedTerms/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
[**acceptedTermsIdRelationshipsTermsGet**](AcceptedTermsAPI.md#acceptedtermsidrelationshipstermsget) | **GET** /acceptedTerms/{id}/relationships/terms | Get terms relationship (\&quot;to-one\&quot;).
[**acceptedTermsPost**](AcceptedTermsAPI.md#acceptedtermspost) | **POST** /acceptedTerms | Create single acceptedTerm.


# **acceptedTermsGet**
```swift
    open class func acceptedTermsGet(filterOwnersId: [String], filterTermsTermsType: [FilterTermsTermsType_acceptedTermsGet], filterTermsIsLatestVersion: [String]? = nil, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> AcceptedTermsMultiResourceDataDocument
```

Get multiple acceptedTerms.

Retrieves multiple acceptedTerms by available filters, or without if applicable.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let filterOwnersId = ["inner_example"] // [String] | User id. Also accepts `me`.
let filterTermsTermsType = ["filterTermsTermsType_example"] // [String] | One of: DEVELOPER, UPLOAD_MARKETPLACE, MERCH_GUIDELINES, TIDAL_CONNECT_DEVELOPER (e.g. `DEVELOPER`)
let filterTermsIsLatestVersion = ["inner_example"] // [String] | Filter by terms.isLatestVersion (optional)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: owners, terms (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: owners, terms (optional)

// Get multiple acceptedTerms.
do {
    let response = try await AcceptedTermsAPI.acceptedTermsGet(filterOwnersId: filterOwnersId, filterTermsTermsType: filterTermsTermsType, filterTermsIsLatestVersion: filterTermsIsLatestVersion, include: include, includeLinkage: includeLinkage)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **filterOwnersId** | [**[String]**](String.md) | User id. Also accepts &#x60;me&#x60;. | 
 **filterTermsTermsType** | [**[String]**](String.md) | One of: DEVELOPER, UPLOAD_MARKETPLACE, MERCH_GUIDELINES, TIDAL_CONNECT_DEVELOPER (e.g. &#x60;DEVELOPER&#x60;) | 
 **filterTermsIsLatestVersion** | [**[String]**](String.md) | Filter by terms.isLatestVersion | [optional] 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: owners, terms | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: owners, terms | [optional] 

### Return type

[**AcceptedTermsMultiResourceDataDocument**](AcceptedTermsMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **acceptedTermsIdRelationshipsOwnersGet**
```swift
    open class func acceptedTermsIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> AcceptedTermsOwnersMultiRelationshipDataDocument
```

Get owners relationship (\"to-many\").

Retrieves owners relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Accepted terms id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: owners (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included owners resources without related content. (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)

// Get owners relationship (\"to-many\").
do {
    let response = try await AcceptedTermsAPI.acceptedTermsIdRelationshipsOwnersGet(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Accepted terms id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: owners | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included owners resources without related content. | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 

### Return type

[**AcceptedTermsOwnersMultiRelationshipDataDocument**](AcceptedTermsOwnersMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **acceptedTermsIdRelationshipsTermsGet**
```swift
    open class func acceptedTermsIdRelationshipsTermsGet(id: String, include: [String]? = nil) async throws -> AcceptedTermsTermsSingleRelationshipDataDocument
```

Get terms relationship (\"to-one\").

Retrieves terms relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Accepted terms id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: terms (optional)

// Get terms relationship (\"to-one\").
do {
    let response = try await AcceptedTermsAPI.acceptedTermsIdRelationshipsTermsGet(id: id, include: include)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Accepted terms id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: terms | [optional] 

### Return type

[**AcceptedTermsTermsSingleRelationshipDataDocument**](AcceptedTermsTermsSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **acceptedTermsPost**
```swift
    open class func acceptedTermsPost(idempotencyKey: String? = nil, acceptedTermsCreateOperationPayload: AcceptedTermsCreateOperationPayload? = nil) async throws -> AcceptedTermsCreateSingleResourceDataDocument
```

Create single acceptedTerm.

Creates a new acceptedTerm.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)
let acceptedTermsCreateOperationPayload = AcceptedTermsCreateOperation_Payload(data: AcceptedTermsCreateOperation_Payload_Data(relationships: AcceptedTermsCreateOperation_Payload_Data_Relationships(terms: AcceptedTermsCreateOperation_Payload_Data_Relationships_Terms(data: AcceptedTermsCreateOperation_Payload_Data_Relationships_Terms_Data(id: "id_example", type: "type_example"))), type: "type_example")) // AcceptedTermsCreateOperationPayload |  (optional)

// Create single acceptedTerm.
do {
    let response = try await AcceptedTermsAPI.acceptedTermsPost(idempotencyKey: idempotencyKey, acceptedTermsCreateOperationPayload: acceptedTermsCreateOperationPayload)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 
 **acceptedTermsCreateOperationPayload** | [**AcceptedTermsCreateOperationPayload**](AcceptedTermsCreateOperationPayload.md) |  | [optional] 

### Return type

[**AcceptedTermsCreateSingleResourceDataDocument**](AcceptedTermsCreateSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: application/vnd.api+json
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

