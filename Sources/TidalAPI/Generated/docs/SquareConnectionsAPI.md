# SquareConnectionsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**squareConnectionsIdGet**](SquareConnectionsAPI.md#squareconnectionsidget) | **GET** /squareConnections/{id} | Get single squareConnection.
[**squareConnectionsIdRelationshipsSelectedSiteGet**](SquareConnectionsAPI.md#squareconnectionsidrelationshipsselectedsiteget) | **GET** /squareConnections/{id}/relationships/selectedSite | Get selectedSite relationship (\&quot;to-one\&quot;).
[**squareConnectionsIdRelationshipsSelectedSitePatch**](SquareConnectionsAPI.md#squareconnectionsidrelationshipsselectedsitepatch) | **PATCH** /squareConnections/{id}/relationships/selectedSite | Update selectedSite relationship (\&quot;to-one\&quot;).
[**squareConnectionsIdRelationshipsSitesGet**](SquareConnectionsAPI.md#squareconnectionsidrelationshipssitesget) | **GET** /squareConnections/{id}/relationships/sites | Get sites relationship (\&quot;to-many\&quot;).
[**squareConnectionsPost**](SquareConnectionsAPI.md#squareconnectionspost) | **POST** /squareConnections | Create single squareConnection.


# **squareConnectionsIdGet**
```swift
    open class func squareConnectionsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> SquareConnectionsSingleResourceDataDocument
```

Get single squareConnection.

Retrieves single squareConnection by id.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Square connection id. Use `me` for the authenticated user's resource
let include = ["inner_example"] // [String] | Include related resources. Available relationships: selectedSite, sites (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: selectedSite, sites (optional)

// Get single squareConnection.
do {
    let response = try await SquareConnectionsAPI.squareConnectionsIdGet(id: id, include: include, includeLinkage: includeLinkage)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Square connection id. Use &#x60;me&#x60; for the authenticated user&#39;s resource | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: selectedSite, sites | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: selectedSite, sites | [optional] 

### Return type

[**SquareConnectionsSingleResourceDataDocument**](SquareConnectionsSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squareConnectionsIdRelationshipsSelectedSiteGet**
```swift
    open class func squareConnectionsIdRelationshipsSelectedSiteGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> SquareConnectionsSelectedSiteSingleRelationshipDataDocument
```

Get selectedSite relationship (\"to-one\").

Retrieves selectedSite relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Square connection id. Use `me` for the authenticated user's resource
let include = ["inner_example"] // [String] | Include related resources. Available relationships: selectedSite (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included selectedSite resources without related content. (optional)

// Get selectedSite relationship (\"to-one\").
do {
    let response = try await SquareConnectionsAPI.squareConnectionsIdRelationshipsSelectedSiteGet(id: id, include: include, includeLinkage: includeLinkage)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Square connection id. Use &#x60;me&#x60; for the authenticated user&#39;s resource | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: selectedSite | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included selectedSite resources without related content. | [optional] 

### Return type

[**SquareConnectionsSelectedSiteSingleRelationshipDataDocument**](SquareConnectionsSelectedSiteSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squareConnectionsIdRelationshipsSelectedSitePatch**
```swift
    open class func squareConnectionsIdRelationshipsSelectedSitePatch(id: String, idempotencyKey: String? = nil, squareConnectionsSelectedSiteRelationshipUpdateOperationPayload: SquareConnectionsSelectedSiteRelationshipUpdateOperationPayload? = nil) async throws -> SquareConnectionsSelectedSiteUpdateSingleRelationshipDataDocument
```

Update selectedSite relationship (\"to-one\").

Replaces the selected Square site. Explicit null data clears the selection without deleting the site. Returns the selected site linkage, or null data when cleared.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Square connection id. Use `me` for the authenticated user's resource
let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)
let squareConnectionsSelectedSiteRelationshipUpdateOperationPayload = SquareConnectionsSelectedSiteRelationshipUpdateOperation_Payload(data: SquareConnectionsSelectedSiteRelationshipUpdateOperation_Payload_Data(id: "id_example", type: "type_example")) // SquareConnectionsSelectedSiteRelationshipUpdateOperationPayload |  (optional)

// Update selectedSite relationship (\"to-one\").
do {
    let response = try await SquareConnectionsAPI.squareConnectionsIdRelationshipsSelectedSitePatch(id: id, idempotencyKey: idempotencyKey, squareConnectionsSelectedSiteRelationshipUpdateOperationPayload: squareConnectionsSelectedSiteRelationshipUpdateOperationPayload)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Square connection id. Use &#x60;me&#x60; for the authenticated user&#39;s resource | 
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 
 **squareConnectionsSelectedSiteRelationshipUpdateOperationPayload** | [**SquareConnectionsSelectedSiteRelationshipUpdateOperationPayload**](SquareConnectionsSelectedSiteRelationshipUpdateOperationPayload.md) |  | [optional] 

### Return type

[**SquareConnectionsSelectedSiteUpdateSingleRelationshipDataDocument**](SquareConnectionsSelectedSiteUpdateSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: application/vnd.api+json
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squareConnectionsIdRelationshipsSitesGet**
```swift
    open class func squareConnectionsIdRelationshipsSitesGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> SquareConnectionsSitesMultiRelationshipDataDocument
```

Get sites relationship (\"to-many\").

Retrieves sites relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Square connection id. Use `me` for the authenticated user's resource
let include = ["inner_example"] // [String] | Include related resources. Available relationships: sites (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included sites resources without related content. (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)

// Get sites relationship (\"to-many\").
do {
    let response = try await SquareConnectionsAPI.squareConnectionsIdRelationshipsSitesGet(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Square connection id. Use &#x60;me&#x60; for the authenticated user&#39;s resource | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: sites | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included sites resources without related content. | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 

### Return type

[**SquareConnectionsSitesMultiRelationshipDataDocument**](SquareConnectionsSitesMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squareConnectionsPost**
```swift
    open class func squareConnectionsPost(idempotencyKey: String? = nil, squareConnectionsCreateOperationPayload: SquareConnectionsCreateOperationPayload? = nil) async throws -> SquareConnectionsCreateSingleResourceDataDocument
```

Create single squareConnection.

Creates a new squareConnection.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)
let squareConnectionsCreateOperationPayload = SquareConnectionsCreateOperation_Payload(data: SquareConnectionsCreateOperation_Payload_Data(type: "type_example"), meta: SquareConnectionsCreateOperation_Payload_Meta(platform: "platform_example", redirectUrl: "redirectUrl_example")) // SquareConnectionsCreateOperationPayload |  (optional)

// Create single squareConnection.
do {
    let response = try await SquareConnectionsAPI.squareConnectionsPost(idempotencyKey: idempotencyKey, squareConnectionsCreateOperationPayload: squareConnectionsCreateOperationPayload)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 
 **squareConnectionsCreateOperationPayload** | [**SquareConnectionsCreateOperationPayload**](SquareConnectionsCreateOperationPayload.md) |  | [optional] 

### Return type

[**SquareConnectionsCreateSingleResourceDataDocument**](SquareConnectionsCreateSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: application/vnd.api+json
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

