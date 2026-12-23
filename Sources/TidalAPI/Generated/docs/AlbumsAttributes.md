# AlbumsAttributes

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**accessType** | **String** | Access type | [optional] 
**ai** | **Bool** | Whether the album is AI-generated | [optional] 
**albumType** | **String** | Album type | 
**availability** | **[String]** | Available usage for this album. Deprecated: use &#39;usageRules&#39; instead. This field will be removed in a future version. | [optional] 
**barcodeId** | **String** |  | [optional] 
**copyright** | [**Copyright**](Copyright.md) |  | [optional] 
**createdAt** | **Date** | Datetime of album creation (ISO 8601) | [optional] 
**duration** | **String** | Duration (ISO 8601) | 
**explicit** | **Bool** | Explicit content | 
**externalLinks** | [ExternalLink] | Album links external to TIDAL API | [optional] 
**mediaTags** | **[String]** |  | 
**numberOfItems** | **Int** | Number of items in album | 
**numberOfTrackItems** | **Int** | Total number of tracks in the album, independent of the entries returned by the items relationship. | 
**numberOfVideoItems** | **Int** | Total number of videos in the album, independent of the entries returned by the items relationship. | 
**numberOfVolumes** | **Int** | Number of volumes | 
**popularity** | **Double** | Popularity (0.0 - 1.0) | 
**published** | **Bool** | Whether the album is published and available to everyone. Present only for uploaded albums. | [optional] 
**releaseDate** | **Date** | Release date (ISO-8601) | [optional] 
**title** | **String** | Album title | 
**type** | **String** | Album type. Deprecated: use &#39;albumType&#39; instead. This field will be removed in a future version. | [optional] 
**version** | **String** | Album version | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


