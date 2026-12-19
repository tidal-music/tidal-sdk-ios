# EditorialPromotionsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**editorialPromotionsIdRelationshipsCoverArtGet**](EditorialPromotionsAPI.md#editorialpromotionsidrelationshipscoverartget) | **GET** /editorialPromotions/{id}/relationships/coverArt | Get coverArt relationship (\&quot;to-many\&quot;).
[**editorialPromotionsIdRelationshipsSubjectGet**](EditorialPromotionsAPI.md#editorialpromotionsidrelationshipssubjectget) | **GET** /editorialPromotions/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).


# **editorialPromotionsIdRelationshipsCoverArtGet**
```swift
    open class func editorialPromotionsIdRelationshipsCoverArtGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil) async throws -> EditorialPromotionsCoverArtMultiRelationshipDataDocument
```

Get coverArt relationship (\"to-many\").

Retrieves coverArt relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Editorial promotion id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: coverArt (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included coverArt resources without related content. (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)

// Get coverArt relationship (\"to-many\").
do {
    let response = try await EditorialPromotionsAPI.editorialPromotionsIdRelationshipsCoverArtGet(id: id, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Editorial promotion id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: coverArt | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included coverArt resources without related content. | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 

### Return type

[**EditorialPromotionsCoverArtMultiRelationshipDataDocument**](EditorialPromotionsCoverArtMultiRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **editorialPromotionsIdRelationshipsSubjectGet**
```swift
    open class func editorialPromotionsIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> EditorialPromotionsSubjectSingleRelationshipDataDocument
```

Get subject relationship (\"to-one\").

Retrieves subject relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Editorial promotion id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included subject resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: subject (optional)

// Get subject relationship (\"to-one\").
do {
    let response = try await EditorialPromotionsAPI.editorialPromotionsIdRelationshipsSubjectGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Editorial promotion id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included subject resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: subject | [optional] 

### Return type

[**EditorialPromotionsSubjectSingleRelationshipDataDocument**](EditorialPromotionsSubjectSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

