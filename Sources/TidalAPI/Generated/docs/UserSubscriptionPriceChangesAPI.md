# UserSubscriptionPriceChangesAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**userSubscriptionPriceChangesGet**](UserSubscriptionPriceChangesAPI.md#usersubscriptionpricechangesget) | **GET** /userSubscriptionPriceChanges | Get multiple userSubscriptionPriceChanges.
[**userSubscriptionPriceChangesIdRelationshipsDecisionGet**](UserSubscriptionPriceChangesAPI.md#usersubscriptionpricechangesidrelationshipsdecisionget) | **GET** /userSubscriptionPriceChanges/{id}/relationships/decision | Get decision relationship (\&quot;to-one\&quot;).


# **userSubscriptionPriceChangesGet**
```swift
    open class func userSubscriptionPriceChangesGet(filterOwnersId: [String], include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> UserSubscriptionPriceChangesMultiResourceDataDocument
```

Get multiple userSubscriptionPriceChanges.

Retrieves multiple userSubscriptionPriceChanges by available filters, or without if applicable.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let filterOwnersId = ["inner_example"] // [String] | User id. Also accepts `me`.
let include = ["inner_example"] // [String] | Include related resources. Available relationships: decision (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: decision (optional)

// Get multiple userSubscriptionPriceChanges.
do {
    let response = try await UserSubscriptionPriceChangesAPI.userSubscriptionPriceChangesGet(filterOwnersId: filterOwnersId, include: include, includeLinkage: includeLinkage)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **filterOwnersId** | [**[String]**](String.md) | User id. Also accepts &#x60;me&#x60;. | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: decision | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: decision | [optional] 

### Return type

[**UserSubscriptionPriceChangesMultiResourceDataDocument**](UserSubscriptionPriceChangesMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **userSubscriptionPriceChangesIdRelationshipsDecisionGet**
```swift
    open class func userSubscriptionPriceChangesIdRelationshipsDecisionGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil) async throws -> UserSubscriptionPriceChangesDecisionSingleRelationshipDataDocument
```

Get decision relationship (\"to-one\").

Retrieves decision relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Price change id
let include = ["inner_example"] // [String] | Include related resources. Available relationships: decision (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included decision resources without related content. (optional)

// Get decision relationship (\"to-one\").
do {
    let response = try await UserSubscriptionPriceChangesAPI.userSubscriptionPriceChangesIdRelationshipsDecisionGet(id: id, include: include, includeLinkage: includeLinkage)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Price change id | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: decision | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included decision resources without related content. | [optional] 

### Return type

[**UserSubscriptionPriceChangesDecisionSingleRelationshipDataDocument**](UserSubscriptionPriceChangesDecisionSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

