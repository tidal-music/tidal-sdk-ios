# TrackSourceFilesAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**trackSourceFilesIdGet**](TrackSourceFilesAPI.md#tracksourcefilesidget) | **GET** /trackSourceFiles/{id} | Get single trackSourceFile.
[**trackSourceFilesIdRelationshipsCommentSummaryGet**](TrackSourceFilesAPI.md#tracksourcefilesidrelationshipscommentsummaryget) | **GET** /trackSourceFiles/{id}/relationships/commentSummary | Get commentSummary relationship (\&quot;to-one\&quot;).
[**trackSourceFilesIdRelationshipsOwnersGet**](TrackSourceFilesAPI.md#tracksourcefilesidrelationshipsownersget) | **GET** /trackSourceFiles/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
[**trackSourceFilesIdRelationshipsReactionSummaryGet**](TrackSourceFilesAPI.md#tracksourcefilesidrelationshipsreactionsummaryget) | **GET** /trackSourceFiles/{id}/relationships/reactionSummary | Get reactionSummary relationship (\&quot;to-one\&quot;).
[**trackSourceFilesIdRelationshipsTrackGet**](TrackSourceFilesAPI.md#tracksourcefilesidrelationshipstrackget) | **GET** /trackSourceFiles/{id}/relationships/track | Get track relationship (\&quot;to-one\&quot;).
[**trackSourceFilesPost**](TrackSourceFilesAPI.md#tracksourcefilespost) | **POST** /trackSourceFiles | Create single trackSourceFile.


# **trackSourceFilesIdGet**
```swift
    open class func trackSourceFilesIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> TrackSourceFilesSingleResourceDataDocument
```

Get single trackSourceFile.

Retrieves single trackSourceFile by id.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Track source file id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: commentSummary, owners, reactionSummary, track (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: commentSummary, owners, reactionSummary, track (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: commentSummary.subject.track (optional)
let shareCode = "shareCode_example" // String | Share code used as a bearer credential for the resource. (optional)

// Get single trackSourceFile.
do {
    let response = try await TrackSourceFilesAPI.trackSourceFilesIdGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Track source file id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: commentSummary, owners, reactionSummary, track | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: commentSummary, owners, reactionSummary, track | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: commentSummary.subject.track | [optional] 
 **shareCode** | **String** | Share code used as a bearer credential for the resource. | [optional] 

### Return type

[**TrackSourceFilesSingleResourceDataDocument**](TrackSourceFilesSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **trackSourceFilesIdRelationshipsCommentSummaryGet**
```swift
    open class func trackSourceFilesIdRelationshipsCommentSummaryGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> TrackSourceFilesCommentSummarySingleRelationshipDataDocument
```

Get commentSummary relationship (\"to-one\").

Retrieves commentSummary relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Track source file id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: commentSummary (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included commentSummary resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: commentSummary.subject.track (optional)
let shareCode = "shareCode_example" // String | Share code used as a bearer credential for the resource. (optional)

// Get commentSummary relationship (\"to-one\").
do {
    let response = try await TrackSourceFilesAPI.trackSourceFilesIdRelationshipsCommentSummaryGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Track source file id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: commentSummary | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included commentSummary resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: commentSummary.subject.track | [optional] 
 **shareCode** | **String** | Share code used as a bearer credential for the resource. | [optional] 

### Return type

[**TrackSourceFilesCommentSummarySingleRelationshipDataDocument**](TrackSourceFilesCommentSummarySingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **trackSourceFilesIdRelationshipsOwnersGet**
```swift
    open class func trackSourceFilesIdRelationshipsOwnersGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, shareCode: String? = nil) async throws -> TrackSourceFilesOwnersMultiRelationshipDataDocument
```

Get owners relationship (\"to-many\").

Retrieves owners relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Track source file id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: owners (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included owners resources without related content. (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)
let shareCode = "shareCode_example" // String | Share code used as a bearer credential for the resource. (optional)

// Get owners relationship (\"to-many\").
do {
    let response = try await TrackSourceFilesAPI.trackSourceFilesIdRelationshipsOwnersGet(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, shareCode: shareCode)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Track source file id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: owners | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included owners resources without related content. | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 
 **shareCode** | **String** | Share code used as a bearer credential for the resource. | [optional] 

### Return type

[**TrackSourceFilesOwnersMultiRelationshipDataDocument**](TrackSourceFilesOwnersMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **trackSourceFilesIdRelationshipsReactionSummaryGet**
```swift
    open class func trackSourceFilesIdRelationshipsReactionSummaryGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> TrackSourceFilesReactionSummarySingleRelationshipDataDocument
```

Get reactionSummary relationship (\"to-one\").

Retrieves reactionSummary relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Track source file id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: reactionSummary (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included reactionSummary resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: reactionSummary.subject.track (optional)
let shareCode = "shareCode_example" // String | Share code used as a bearer credential for the resource. (optional)

// Get reactionSummary relationship (\"to-one\").
do {
    let response = try await TrackSourceFilesAPI.trackSourceFilesIdRelationshipsReactionSummaryGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Track source file id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: reactionSummary | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included reactionSummary resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: reactionSummary.subject.track | [optional] 
 **shareCode** | **String** | Share code used as a bearer credential for the resource. | [optional] 

### Return type

[**TrackSourceFilesReactionSummarySingleRelationshipDataDocument**](TrackSourceFilesReactionSummarySingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **trackSourceFilesIdRelationshipsTrackGet**
```swift
    open class func trackSourceFilesIdRelationshipsTrackGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil, shareCode: String? = nil) async throws -> TrackSourceFilesTrackSingleRelationshipDataDocument
```

Get track relationship (\"to-one\").

The track this file is the source of.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Track source file id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: track (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included track resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: track (optional)
let shareCode = "shareCode_example" // String | Share code used as a bearer credential for the resource. (optional)

// Get track relationship (\"to-one\").
do {
    let response = try await TrackSourceFilesAPI.trackSourceFilesIdRelationshipsTrackGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia, shareCode: shareCode)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Track source file id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: track | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included track resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: track | [optional] 
 **shareCode** | **String** | Share code used as a bearer credential for the resource. | [optional] 

### Return type

[**TrackSourceFilesTrackSingleRelationshipDataDocument**](TrackSourceFilesTrackSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **trackSourceFilesPost**
```swift
    open class func trackSourceFilesPost(idempotencyKey: String? = nil, trackSourceFilesCreateOperationPayload: TrackSourceFilesCreateOperationPayload? = nil) async throws -> TrackSourceFilesCreateSingleResourceDataDocument
```

Create single trackSourceFile.

Create a track source file. <p/> The response contains an upload link that must be used to upload the actual content.<p/> The headers in the upload link response must be sent doing the actual upload. 

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)
let trackSourceFilesCreateOperationPayload = TrackSourceFilesCreateOperation_Payload(data: TrackSourceFilesCreateOperation_Payload_Data(attributes: TrackSourceFilesCreateOperation_Payload_Data_Attributes(md5Hash: "md5Hash_example", size: 123), relationships: TrackSourceFilesCreateOperation_Payload_Data_Relationships(track: TrackSourceFilesCreateOperation_Payload_Data_Relationships_Track(data: TrackSourceFilesCreateOperation_Payload_Data_Relationships_Track_Data(id: "id_example", type: "type_example"), id: "id_example", type: "type_example")), type: "type_example")) // TrackSourceFilesCreateOperationPayload |  (optional)

// Create single trackSourceFile.
do {
    let response = try await TrackSourceFilesAPI.trackSourceFilesPost(idempotencyKey: idempotencyKey, trackSourceFilesCreateOperationPayload: trackSourceFilesCreateOperationPayload)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 
 **trackSourceFilesCreateOperationPayload** | [**TrackSourceFilesCreateOperationPayload**](TrackSourceFilesCreateOperationPayload.md) |  | [optional] 

### Return type

[**TrackSourceFilesCreateSingleResourceDataDocument**](TrackSourceFilesCreateSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: application/vnd.api+json
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

