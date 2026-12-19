# ResourceGrantsAPI

All URIs are relative to *https://openapi.tidal.com/v2*

Method | HTTP request | Description
------------- | ------------- | -------------
[**resourceGrantsGet**](ResourceGrantsAPI.md#resourcegrantsget) | **GET** /resourceGrants | Get multiple resourceGrants.
[**resourceGrantsIdDelete**](ResourceGrantsAPI.md#resourcegrantsiddelete) | **DELETE** /resourceGrants/{id} | Delete single resourceGrant.
[**resourceGrantsIdGet**](ResourceGrantsAPI.md#resourcegrantsidget) | **GET** /resourceGrants/{id} | Get single resourceGrant.
[**resourceGrantsIdPatch**](ResourceGrantsAPI.md#resourcegrantsidpatch) | **PATCH** /resourceGrants/{id} | Update single resourceGrant.
[**resourceGrantsIdRelationshipsGranteeGet**](ResourceGrantsAPI.md#resourcegrantsidrelationshipsgranteeget) | **GET** /resourceGrants/{id}/relationships/grantee | Get grantee relationship (\&quot;to-one\&quot;).
[**resourceGrantsIdRelationshipsInvitationGet**](ResourceGrantsAPI.md#resourcegrantsidrelationshipsinvitationget) | **GET** /resourceGrants/{id}/relationships/invitation | Get invitation relationship (\&quot;to-one\&quot;).
[**resourceGrantsIdRelationshipsSubjectGet**](ResourceGrantsAPI.md#resourcegrantsidrelationshipssubjectget) | **GET** /resourceGrants/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
[**resourceGrantsPost**](ResourceGrantsAPI.md#resourcegrantspost) | **POST** /resourceGrants | Create single resourceGrant.


# **resourceGrantsGet**
```swift
    open class func resourceGrantsGet(filterGrantee: String? = nil, filterRole: FilterRole_resourceGrantsGet? = nil, filterSelfAppliesTo: String? = nil, filterSubject: String? = nil, include: [String]? = nil, includeLinkage: [String]? = nil, pageCursor: String? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantsMultiResourceDataDocument
```

Get multiple resourceGrants.

Retrieves multiple resourceGrants by available filters, or without if applicable.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let filterGrantee = "filterGrantee_example" // String | Filter by grantee. Use `groups:everyone` for the Everyone group. Also accepts `users:me`. (optional)
let filterRole = "filterRole_example" // String | One of: VIEWER, COLLABORATOR, OWNER (e.g. `VIEWER`) (optional)
let filterSelfAppliesTo = "filterSelfAppliesTo_example" // String | Album, track or folder whose grants are listed, including those on its ancestor folders and albums. Each grant keeps the subject it is stored on. Also accepts `folders:me`. (optional)
let filterSubject = "filterSubject_example" // String | Filter by subject. Required unless `filter[self][appliesTo]` is used. The subject's owner reads all its grants; other callers read only grants made directly to them. Also accepts `folders:me`. (optional)
let include = ["inner_example"] // [String] | Include related resources. Available relationships: grantee, invitation, subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: grantee, invitation, subject (optional)
let pageCursor = "pageCursor_example" // String | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: grantee.artist.albums (optional)

// Get multiple resourceGrants.
do {
    let response = try await ResourceGrantsAPI.resourceGrantsGet(filterGrantee: filterGrantee, filterRole: filterRole, filterSelfAppliesTo: filterSelfAppliesTo, filterSubject: filterSubject, include: include, includeLinkage: includeLinkage, pageCursor: pageCursor, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **filterGrantee** | **String** | Filter by grantee. Use &#x60;groups:everyone&#x60; for the Everyone group. Also accepts &#x60;users:me&#x60;. | [optional] 
 **filterRole** | **String** | One of: VIEWER, COLLABORATOR, OWNER (e.g. &#x60;VIEWER&#x60;) | [optional] 
 **filterSelfAppliesTo** | **String** | Album, track or folder whose grants are listed, including those on its ancestor folders and albums. Each grant keeps the subject it is stored on. Also accepts &#x60;folders:me&#x60;. | [optional] 
 **filterSubject** | **String** | Filter by subject. Required unless &#x60;filter[self][appliesTo]&#x60; is used. The subject&#39;s owner reads all its grants; other callers read only grants made directly to them. Also accepts &#x60;folders:me&#x60;. | [optional] 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: grantee, invitation, subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: grantee, invitation, subject | [optional] 
 **pageCursor** | **String** | Server-generated cursor value pointing a certain page of items. Optional, targets first page if not specified | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: grantee.artist.albums | [optional] 

### Return type

[**ResourceGrantsMultiResourceDataDocument**](ResourceGrantsMultiResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resourceGrantsIdDelete**
```swift
    open class func resourceGrantsIdDelete(id: String, idempotencyKey: String? = nil) async throws -> MutationResponseDocument
```

Delete single resourceGrant.

Deletes existing resourceGrant.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Opaque resource grant ID
let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)

// Delete single resourceGrant.
do {
    let response = try await ResourceGrantsAPI.resourceGrantsIdDelete(id: id, idempotencyKey: idempotencyKey)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Opaque resource grant ID | 
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 

### Return type

[**MutationResponseDocument**](MutationResponseDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resourceGrantsIdGet**
```swift
    open class func resourceGrantsIdGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantsSingleResourceDataDocument
```

Get single resourceGrant.

Retrieves single resourceGrant by id.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Opaque resource grant ID
let include = ["inner_example"] // [String] | Include related resources. Available relationships: grantee, invitation, subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return relationship linkage without related content. Available direct relationships: grantee, invitation, subject (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: grantee.artist.albums (optional)

// Get single resourceGrant.
do {
    let response = try await ResourceGrantsAPI.resourceGrantsIdGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Opaque resource grant ID | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: grantee, invitation, subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return relationship linkage without related content. Available direct relationships: grantee, invitation, subject | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: grantee.artist.albums | [optional] 

### Return type

[**ResourceGrantsSingleResourceDataDocument**](ResourceGrantsSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE), [Client_Credentials](../README.md#Client_Credentials)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resourceGrantsIdPatch**
```swift
    open class func resourceGrantsIdPatch(id: String, idempotencyKey: String? = nil, resourceGrantsUpdateOperationPayload: ResourceGrantsUpdateOperationPayload? = nil) async throws -> ResourceGrantsUpdateSingleResourceDataDocument
```

Update single resourceGrant.

Updates existing resourceGrant.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Opaque resource grant ID
let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)
let resourceGrantsUpdateOperationPayload = ResourceGrantsUpdateOperation_Payload(data: ResourceGrantsUpdateOperation_Payload_Data(attributes: ResourceGrantsUpdateOperation_Payload_Data_Attributes(role: "role_example"), id: "id_example", type: "type_example")) // ResourceGrantsUpdateOperationPayload |  (optional)

// Update single resourceGrant.
do {
    let response = try await ResourceGrantsAPI.resourceGrantsIdPatch(id: id, idempotencyKey: idempotencyKey, resourceGrantsUpdateOperationPayload: resourceGrantsUpdateOperationPayload)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Opaque resource grant ID | 
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 
 **resourceGrantsUpdateOperationPayload** | [**ResourceGrantsUpdateOperationPayload**](ResourceGrantsUpdateOperationPayload.md) |  | [optional] 

### Return type

[**ResourceGrantsUpdateSingleResourceDataDocument**](ResourceGrantsUpdateSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: application/vnd.api+json
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resourceGrantsIdRelationshipsGranteeGet**
```swift
    open class func resourceGrantsIdRelationshipsGranteeGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantsGranteeSingleRelationshipDataDocument
```

Get grantee relationship (\"to-one\").

Retrieves grantee relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Opaque resource grant ID
let include = ["inner_example"] // [String] | Include related resources. Available relationships: grantee (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included grantee resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: grantee.artist.albums (optional)

// Get grantee relationship (\"to-one\").
do {
    let response = try await ResourceGrantsAPI.resourceGrantsIdRelationshipsGranteeGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Opaque resource grant ID | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: grantee | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included grantee resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: grantee.artist.albums | [optional] 

### Return type

[**ResourceGrantsGranteeSingleRelationshipDataDocument**](ResourceGrantsGranteeSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resourceGrantsIdRelationshipsInvitationGet**
```swift
    open class func resourceGrantsIdRelationshipsInvitationGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantsInvitationSingleRelationshipDataDocument
```

Get invitation relationship (\"to-one\").

Retrieves invitation relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Opaque resource grant ID
let include = ["inner_example"] // [String] | Include related resources. Available relationships: invitation (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included invitation resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: invitation.subject (optional)

// Get invitation relationship (\"to-one\").
do {
    let response = try await ResourceGrantsAPI.resourceGrantsIdRelationshipsInvitationGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Opaque resource grant ID | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: invitation | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included invitation resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: invitation.subject | [optional] 

### Return type

[**ResourceGrantsInvitationSingleRelationshipDataDocument**](ResourceGrantsInvitationSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resourceGrantsIdRelationshipsSubjectGet**
```swift
    open class func resourceGrantsIdRelationshipsSubjectGet(id: String, include: [String]? = nil, includeLinkage: [String]? = nil, replaceMedia: String? = nil) async throws -> ResourceGrantsSubjectSingleRelationshipDataDocument
```

Get subject relationship (\"to-one\").

Retrieves subject relationship.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let id = "id_example" // String | Opaque resource grant ID
let include = ["inner_example"] // [String] | Include related resources. Available relationships: subject (optional)
let includeLinkage = ["inner_example"] // [String] | Return nested relationship linkage on included subject resources without related content. (optional)
let replaceMedia = "replaceMedia_example" // String | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow `include` syntax. Example: subject (optional)

// Get subject relationship (\"to-one\").
do {
    let response = try await ResourceGrantsAPI.resourceGrantsIdRelationshipsSubjectGet(id: id, include: include, includeLinkage: includeLinkage, replaceMedia: replaceMedia)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String** | Opaque resource grant ID | 
 **include** | [**[String]**](String.md) | Include related resources. Available relationships: subject | [optional] 
 **includeLinkage** | [**[String]**](String.md) | Return nested relationship linkage on included subject resources without related content. | [optional] 
 **replaceMedia** | **String** | Applies context-dependent replacements to media resource identifiers in selected relationships without changing stored data. Paths are comma-separated and follow &#x60;include&#x60; syntax. Example: subject | [optional] 

### Return type

[**ResourceGrantsSubjectSingleRelationshipDataDocument**](ResourceGrantsSubjectSingleRelationshipDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resourceGrantsPost**
```swift
    open class func resourceGrantsPost(idempotencyKey: String? = nil, resourceGrantsCreateOperationPayload: ResourceGrantsCreateOperationPayload? = nil) async throws -> ResourceGrantsCreateSingleResourceDataDocument
```

Create single resourceGrant.

Create a direct grant from `role`, `subject` and `grantee`. Alternatively, redeem an invitation with only the `invitation` relationship: the caller receives the invitation's role on its subject, and the response is the caller's grant. Redeeming again returns the same grant. Every redemption, repeated ones included, needs a password-protected invitation's password and counts as a use of a limited invitation; password attempts are rate limited. The invitation's creator cannot redeem it.

### Example
```swift
// The following code samples are still beta. For any issue, please report via http://github.com/OpenAPITools/openapi-generator/issues/new
import OpenAPIClient

let idempotencyKey = "idempotencyKey_example" // String | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. (optional)
let resourceGrantsCreateOperationPayload = ResourceGrantsCreateOperation_Payload(data: ResourceGrantsCreateOperation_Payload_Data(attributes: ResourceGrantsCreateOperation_Payload_Data_Attributes(role: "role_example"), relationships: ResourceGrantsCreateOperation_Payload_Data_Relationships(grantee: ResourceGrantsGranteeLinkage(data: ResourceGrantsGrantee(id: "id_example", type: "type_example")), invitation: ResourceGrantsInvitationLinkage(data: ResourceGrantsInvitation(id: "id_example", type: "type_example")), subject: ResourceGrantsSubjectLinkage(data: ResourceGrantsSubject(id: "id_example", type: "type_example"))), type: "type_example"), meta: ResourceGrantsCreateOperation_Payload_Meta(password: "password_example")) // ResourceGrantsCreateOperationPayload |  (optional)

// Create single resourceGrant.
do {
    let response = try await ResourceGrantsAPI.resourceGrantsPost(idempotencyKey: idempotencyKey, resourceGrantsCreateOperationPayload: resourceGrantsCreateOperationPayload)
    dump(response)
} catch {
    print(error)
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String** | Unique idempotency key for safe retry of mutation requests. If the same caller repeats a key with the same method, path, query and payload, the original response is replayed. If the request differs, a 409 error is returned. | [optional] 
 **resourceGrantsCreateOperationPayload** | [**ResourceGrantsCreateOperationPayload**](ResourceGrantsCreateOperationPayload.md) |  | [optional] 

### Return type

[**ResourceGrantsCreateSingleResourceDataDocument**](ResourceGrantsCreateSingleResourceDataDocument.md)

### Authorization

[Authorization_Code_PKCE](../README.md#Authorization_Code_PKCE)

### HTTP request headers

 - **Content-Type**: application/vnd.api+json
 - **Accept**: application/vnd.api+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

