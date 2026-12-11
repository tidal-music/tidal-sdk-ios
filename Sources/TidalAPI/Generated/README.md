# Swift5 API client for OpenAPIClient

The TIDAL API is a [JSON:API](https://jsonapi.org/)-compliant web API exposing TIDAL's music catalogue, metadata, and user functionality. Guides, authorization documentation, and API key management live at [developer.tidal.com](https://developer.tidal.com).

All endpoints exchange `application/vnd.api+json` documents per the [JSON:API specification](https://jsonapi.org/format/): [resource objects](https://jsonapi.org/format/#document-resource-objects) with `attributes` and `relationships`, [compound documents](https://jsonapi.org/format/#document-compound-documents) via `include`, and standard [error objects](https://jsonapi.org/format/#error-objects).

### Authentication and authorization

Every request requires an OAuth 2.0 access token in the `Authorization: Bearer` header. Tokens are issued at `https://auth.tidal.com/v1/oauth2/token` via the client-credentials flow (server-to-server) or the authorization-code + PKCE flow (user context; authorize at `https://login.tidal.com/authorize`). Each endpoint documents which flows it accepts, the access tier it requires, and the scopes that apply. Access tiers are hierarchical and assigned per client: a client can access endpoints and fields that require its own tier or a lower one. Your client's tier is shown on the [developer dashboard](https://developer.tidal.com/dashboard). Scopes protect private user data: fields you are not authorized to read are redacted from the response rather than causing an error, and resources you cannot access at all behave as if they do not exist. See the [authorization guide](https://developer.tidal.com/documentation/api-sdk/api-sdk-authorization) for details.

### Common wire types and compatibility

Each property's schema is authoritative for its allowed values, format, requiredness, nullability, and constraints. A standard defines how a value is represented; an individual schema may support only a documented subset.

A response omits a member that has no value instead of sending `null`, so treat an absent optional member as having no value. The only exception is the `data` of an empty to-one relationship, which is `null`.

- **Enums** use `UPPER_CASE_UNDERSCORE`, except JSON:API resource types, which use plural camelCase names such as `playlistGenerationSchedules`. New values can be added to any enum at any time, so treat unknown values as forward-compatible rather than errors.
- **Resource IDs** are opaque strings. A few resources document well-known IDs for permanent system singleton instances; compare those IDs by exact value. Never parse, construct, or infer meaning from any other `id`, even when its current representation resembles an integer, UUID, or another recognizable value. Other properties explicitly marked with OpenAPI `format: uuid` are UUIDs.
- **Dates and times** use ISO 8601. Date-times use the OpenAPI `date-time` format (`2024-05-01T12:00:00Z`), dates use `YYYY-MM-DD`, and durations use values such as `PT3M5S`.
- **Recurrence frequencies** use RFC 5545 `FREQ` names such as `DAILY`, `WEEKLY`, and `MONTHLY`. The property's enum lists the frequencies that field currently supports.
- **Weekdays** use `MONDAY` through `SUNDAY`.
- **Time zones** use IANA Time Zone Database identifiers such as `Europe/Stockholm`, not abbreviations or raw UTC offsets for recurring civil-time schedules.
- **Country codes** use ISO 3166-1 alpha-2; the shared country type also accepts `WW` for worldwide. **Locales** use IETF BCP 47 language tags such as `en-US`.
- **Currencies** use ISO 4217 codes. Monetary amounts are decimal strings; each field defines its sign and precision constraints.
- **Colors** use three- or six-digit hexadecimal strings (`#RGB` or `#RRGGBB`). Resource links to external URLs use JSON:API link objects with an `href` member.

### Relationships and includes

[Relationships](https://jsonapi.org/format/#document-resource-object-relationships) are returned only on request: [`include`](https://jsonapi.org/format/#fetching-includes) selects linkage and related content, while `includeLinkage` selects authorized linkage only. A relationship that was not requested is absent from the response, not empty. The full set of relationships a resource supports is documented in its schema.

Request related resources in one round trip with `?include=`, a comma-separated list of dot-separated relationship paths, for example `include=coverArt,artists.profileArt` on an album. A nested path automatically embeds its intermediate resources: `artists.profileArt` includes the artists as well as their profile art. Include paths are always relative to the request's root resource, also on relationship endpoints. Including a relationship never changes the primary data; the related resources are added to `included`.

On resource GET endpoints, `includeLinkage` accepts comma-separated direct relationship names, for example `includeLinkage=subject,viewer`. It does not load related resources or add an `included` section. Nested paths and type qualifiers are unsupported. To-many linkage retains its normal pagination and relationship `next` links. Selecting the same relationship with both parameters applies full include behavior and reads the relationship once.

Include paths are validated: a path that cannot be resolved against the resources' documented relationships is rejected with `400`. Include trees are also bounded in path depth (default 3 levels) and in the total number of distinct resources they name (default 10); individual endpoints may apply different limits. Both selectors share the include-node limit, counting overlapping roots once. A request exceeding either limit is rejected with `400`, with the effective limit stated in the error.

### Filtering, sorting, pagination

- [`filter[<memberPath>]=value`](https://jsonapi.org/format/#fetching-filtering) filters primary data by equality. Each endpoint lists its available filters; most collections require at least one.
- Where supported, resource identifier filters take compact `type:id` values: `filter[subject]=tracks:123` matches a related resource by type and ID, while `filter[subject.id]=123` and `filter[subject.type]=tracks` match either component. Where multiple identifiers are accepted, comma-separated values match any complete pair. When a member path names a to-many relationship, at least one related resource must match; filtering does not trim that relationship. On collection and to-many relationship reads, the reserved root `self` (`filter[self]=tracks:123`) filters primary data itself.
- Where explicitly documented, `filter[<memberPath>][ne]=value` negates the complete equality predicate. When the member path names a to-many relationship, no related ID may match any supplied value; a known-empty relationship matches. Operators are separate from values. Supplied comparisons combine with AND. For a required filter with multiple supported comparisons, at least one must be supplied; the parameter descriptions identify these alternatives. Unsupported operators and groups return `400`.
- Where documented, `filter[<path>][<operator>]=value` applies an endpoint-defined operator, such as `filter[self][matchesQuery]`. Its meaning is described per endpoint, and it combines with other filters by AND.
- [`sort=<memberPath>`](https://jsonapi.org/format/#fetching-sorting) sorts ascending, `-<memberPath>` descending (`sort=-addedAt`). Filter and sort member paths are relative to primary data.
- Parameters an endpoint cannot honor are rejected with `400`: a `filter[...]` parameter the endpoint does not document (the error lists the available filters), or `sort` on an endpoint that documents no sort values.
- [Pagination](https://jsonapi.org/format/#fetching-pagination) is cursor-based: responses carry `links.self` and, while more pages exist, `links.next` with an opaque `page[cursor]`. Follow `next` until it is absent; there are no offset or total-page parameters. Collection sizes, when available, appear as `meta.total` and may be approximate.

### Type qualifiers

Where a relationship can contain several resource types, a path segment may be prefixed with a concrete type to scope which type's member is accessed. A playlist's `items` are `tracks` or `videos`: `GET /playlists/{id}?include=items.tracks:albums` resolves `albums` only for the items that are tracks. Qualifiers scope member access; they never filter which resources appear in a relationship. They can be chained.

The same syntax applies to `filter` and `sort` member paths on endpoints that support it; where supported, the qualified member is listed among the endpoint's documented filters and sort values. The syntax follows JSON:API proposal [json-api#1695](https://github.com/json-api/json-api/issues/1695).

### The `me` alias

Where supported, `me` aliases the authenticated user's dedicated resource ID for the referenced resource type. It works in paths, resource identifier filters, compact identifiers (`type:me`), resource PATCH primary IDs and standalone relationship mutation identifiers, with the same meaning as the resolved ID. Reads using the alias are `no-store`.

### Mutations

- [Partial updates](https://jsonapi.org/format/#crud-updating-resource-attributes) distinguish three wire states for nullable attributes: omission leaves the current value unchanged, an explicit `null` clears it, and a concrete value updates it.
- Every mutation accepts an [`Idempotency-Key`](https://www.ietf.org/archive/id/draft-ietf-httpapi-idempotency-key-header-07.html) header. Keys are scoped to the client and the authenticated user. Once the original request has completed, retrying it with the same key, method, path, query and payload within one hour replays its response; a retry while it is still processing is rejected with `409`, and the same key with a different method, path, query or payload with `422`.
- After a successful write, your own subsequent reads reflect the change; other clients may observe it with a delay.

### Resource revisions and concurrent editing

Where supported, `attributes.revision` identifies the resource's documented aggregate state; a relationship collection with its own revision uses document `meta.revision`. Revisions are nonnegative integers that increase when covered state changes. Compare them only within the same identity and scope, preserve the exact value, and never calculate the next revision. Related content, viewer projections and independent sources are not automatically covered.

Guarded mutations accept the observed value as top-level `meta.expectedRevision`. Each operation declares its scope and whether the precondition is required. A mismatch returns `409`; missing required input returns `400`. Refresh and reconcile after a conflict, then submit a new operation with a new idempotency key. An identical retry with the original key replays a recorded success under the idempotency contract. Resource revisions are not HTTP ETags.

Returned revisions describe observed snapshots, not reservations for later writes. Background changes can advance them immediately after a successful response.

### Media resource replacements

Media resources (`tracks`, `videos`, and `albums`) can become unavailable in a country when licensing rights change. By default, TIDAL API returns the resource identifiers originally stored in a collection. This keeps ordinary reads predictable and consistent.

If a stored media resource is unavailable for the effective country, TIDAL may identify a contextually applicable alternative that is available there. Replacement is best effort, so an alternative is not always available. Replacement never changes the stored collection.

TIDAL API provides two ways to work with replacements:

1. **Inspect the `replacement` relationship.** A media resource can expose its applicable alternative through the `replacement` relationship. Include this relationship when a client needs both the original and replacement identifiers or wants to decide whether to use the replacement.

2. **Apply replacements with `replaceMedia`.** Clients can use `replaceMedia` to substitute applicable replacements directly into selected relationship data in the response. The parameter accepts relationship paths using the same syntax as `include`. Substitution preserves relationship order and metadata, and each identifier's `meta.replacement` states whether it was `ORIGINAL`, `REPLACED`, or `NOT_REPLACED`.

For example, `GET /playlists/{id}?include=items&replaceMedia=items` applies replacements to media identifiers in the playlist's `items` relationship.

### Compression

Responses are gzip-compressed when the request includes `Accept-Encoding: gzip` (bodies over 2 KB).

### Versioning and deprecation

Changes to the API are backward compatible, except for the removal of deprecated functionality. Deprecated endpoints, parameters, and fields are marked `deprecated` in this specification, with the replacement noted in their description. They keep working for at least six months after being marked, and are only removed once a replacement is generally available.

`info.version` identifies the version of this specification using [CalVer](https://calver.org) `YYYY.MM.DD.N`: the UTC date and a counter for that day. It does not indicate compatibility.

## Overview
This API client was generated by the [OpenAPI Generator](https://openapi-generator.tech) project.  By using the [openapi-spec](https://github.com/OAI/OpenAPI-Specification) from a remote server, you can easily generate an API client.

- API version: 2026.12.10.1
- Package version: 
- Generator version: 7.28.0
- Build package: org.openapitools.codegen.languages.Swift5ClientCodegen
For more information, please visit [https://github.com/orgs/tidal-music/discussions](https://github.com/orgs/tidal-music/discussions)

## Installation

### Carthage

Run `carthage update`

### CocoaPods

Run `pod install`

## Documentation for API Endpoints

All URIs are relative to *https://openapi.tidal.com/v2*

Class | Method | HTTP request | Description
------------ | ------------- | ------------- | -------------
*AcceptedTermsAPI* | [**acceptedTermsGet**](docs/AcceptedTermsAPI.md#acceptedtermsget) | **GET** /acceptedTerms | Get multiple acceptedTerms.
*AcceptedTermsAPI* | [**acceptedTermsIdRelationshipsOwnersGet**](docs/AcceptedTermsAPI.md#acceptedtermsidrelationshipsownersget) | **GET** /acceptedTerms/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*AcceptedTermsAPI* | [**acceptedTermsIdRelationshipsTermsGet**](docs/AcceptedTermsAPI.md#acceptedtermsidrelationshipstermsget) | **GET** /acceptedTerms/{id}/relationships/terms | Get terms relationship (\&quot;to-one\&quot;).
*AcceptedTermsAPI* | [**acceptedTermsPost**](docs/AcceptedTermsAPI.md#acceptedtermspost) | **POST** /acceptedTerms | Create single acceptedTerm.
*AlbumStatisticsAPI* | [**albumStatisticsIdGet**](docs/AlbumStatisticsAPI.md#albumstatisticsidget) | **GET** /albumStatistics/{id} | Get single albumStatistic.
*AlbumStatisticsAPI* | [**albumStatisticsIdRelationshipsOwnersGet**](docs/AlbumStatisticsAPI.md#albumstatisticsidrelationshipsownersget) | **GET** /albumStatistics/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsGet**](docs/AlbumsAPI.md#albumsget) | **GET** /albums | Get multiple albums.
*AlbumsAPI* | [**albumsIdDelete**](docs/AlbumsAPI.md#albumsiddelete) | **DELETE** /albums/{id} | Delete single album.
*AlbumsAPI* | [**albumsIdGet**](docs/AlbumsAPI.md#albumsidget) | **GET** /albums/{id} | Get single album.
*AlbumsAPI* | [**albumsIdPatch**](docs/AlbumsAPI.md#albumsidpatch) | **PATCH** /albums/{id} | Update single album.
*AlbumsAPI* | [**albumsIdRelationshipsAlbumStatisticsGet**](docs/AlbumsAPI.md#albumsidrelationshipsalbumstatisticsget) | **GET** /albums/{id}/relationships/albumStatistics | Get albumStatistics relationship (\&quot;to-one\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsArtistsGet**](docs/AlbumsAPI.md#albumsidrelationshipsartistsget) | **GET** /albums/{id}/relationships/artists | Get artists relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsArtistsPatch**](docs/AlbumsAPI.md#albumsidrelationshipsartistspatch) | **PATCH** /albums/{id}/relationships/artists | Update artists relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsCoverArtGet**](docs/AlbumsAPI.md#albumsidrelationshipscoverartget) | **GET** /albums/{id}/relationships/coverArt | Get coverArt relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsCoverArtPatch**](docs/AlbumsAPI.md#albumsidrelationshipscoverartpatch) | **PATCH** /albums/{id}/relationships/coverArt | Update coverArt relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsGenresGet**](docs/AlbumsAPI.md#albumsidrelationshipsgenresget) | **GET** /albums/{id}/relationships/genres | Get genres relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsItemsGet**](docs/AlbumsAPI.md#albumsidrelationshipsitemsget) | **GET** /albums/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsItemsPatch**](docs/AlbumsAPI.md#albumsidrelationshipsitemspatch) | **PATCH** /albums/{id}/relationships/items | Update items relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsLocationGet**](docs/AlbumsAPI.md#albumsidrelationshipslocationget) | **GET** /albums/{id}/relationships/location | Get location relationship (\&quot;to-one\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsOwnersGet**](docs/AlbumsAPI.md#albumsidrelationshipsownersget) | **GET** /albums/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsPriceConfigGet**](docs/AlbumsAPI.md#albumsidrelationshipspriceconfigget) | **GET** /albums/{id}/relationships/priceConfig | Get priceConfig relationship (\&quot;to-one\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsProvidersGet**](docs/AlbumsAPI.md#albumsidrelationshipsprovidersget) | **GET** /albums/{id}/relationships/providers | Get providers relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsReplacementGet**](docs/AlbumsAPI.md#albumsidrelationshipsreplacementget) | **GET** /albums/{id}/relationships/replacement | Get replacement relationship (\&quot;to-one\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsSharesGet**](docs/AlbumsAPI.md#albumsidrelationshipssharesget) | **GET** /albums/{id}/relationships/shares | Get shares relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsSimilarAlbumsGet**](docs/AlbumsAPI.md#albumsidrelationshipssimilaralbumsget) | **GET** /albums/{id}/relationships/similarAlbums | Get similarAlbums relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsSuggestedCoverArtsGet**](docs/AlbumsAPI.md#albumsidrelationshipssuggestedcoverartsget) | **GET** /albums/{id}/relationships/suggestedCoverArts | Get suggestedCoverArts relationship (\&quot;to-many\&quot;).
*AlbumsAPI* | [**albumsIdRelationshipsUsageRulesGet**](docs/AlbumsAPI.md#albumsidrelationshipsusagerulesget) | **GET** /albums/{id}/relationships/usageRules | Get usageRules relationship (\&quot;to-one\&quot;).
*AlbumsAPI* | [**albumsPost**](docs/AlbumsAPI.md#albumspost) | **POST** /albums | Create single album.
*AppreciationsAPI* | [**appreciationsPost**](docs/AppreciationsAPI.md#appreciationspost) | **POST** /appreciations | Create single appreciation.
*ArtistBiographiesAPI* | [**artistBiographiesIdGet**](docs/ArtistBiographiesAPI.md#artistbiographiesidget) | **GET** /artistBiographies/{id} | Get single artistBiographie.
*ArtistBiographiesAPI* | [**artistBiographiesIdPatch**](docs/ArtistBiographiesAPI.md#artistbiographiesidpatch) | **PATCH** /artistBiographies/{id} | Update single artistBiographie.
*ArtistBiographiesAPI* | [**artistBiographiesIdRelationshipsOwnersGet**](docs/ArtistBiographiesAPI.md#artistbiographiesidrelationshipsownersget) | **GET** /artistBiographies/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ArtistClaimStatusesAPI* | [**artistClaimStatusesGet**](docs/ArtistClaimStatusesAPI.md#artistclaimstatusesget) | **GET** /artistClaimStatuses | Get multiple artistClaimStatuses.
*ArtistClaimsAPI* | [**artistClaimsGet**](docs/ArtistClaimsAPI.md#artistclaimsget) | **GET** /artistClaims | Get multiple artistClaims.
*ArtistClaimsAPI* | [**artistClaimsIdDelete**](docs/ArtistClaimsAPI.md#artistclaimsiddelete) | **DELETE** /artistClaims/{id} | Delete single artistClaim.
*ArtistClaimsAPI* | [**artistClaimsIdGet**](docs/ArtistClaimsAPI.md#artistclaimsidget) | **GET** /artistClaims/{id} | Get single artistClaim.
*ArtistClaimsAPI* | [**artistClaimsIdPatch**](docs/ArtistClaimsAPI.md#artistclaimsidpatch) | **PATCH** /artistClaims/{id} | Update single artistClaim.
*ArtistClaimsAPI* | [**artistClaimsIdRelationshipsAcceptedArtistsGet**](docs/ArtistClaimsAPI.md#artistclaimsidrelationshipsacceptedartistsget) | **GET** /artistClaims/{id}/relationships/acceptedArtists | Get acceptedArtists relationship (\&quot;to-many\&quot;).
*ArtistClaimsAPI* | [**artistClaimsIdRelationshipsAcceptedArtistsPatch**](docs/ArtistClaimsAPI.md#artistclaimsidrelationshipsacceptedartistspatch) | **PATCH** /artistClaims/{id}/relationships/acceptedArtists | Update acceptedArtists relationship (\&quot;to-many\&quot;).
*ArtistClaimsAPI* | [**artistClaimsIdRelationshipsOwnersGet**](docs/ArtistClaimsAPI.md#artistclaimsidrelationshipsownersget) | **GET** /artistClaims/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ArtistClaimsAPI* | [**artistClaimsIdRelationshipsRecommendedArtistsGet**](docs/ArtistClaimsAPI.md#artistclaimsidrelationshipsrecommendedartistsget) | **GET** /artistClaims/{id}/relationships/recommendedArtists | Get recommendedArtists relationship (\&quot;to-many\&quot;).
*ArtistClaimsAPI* | [**artistClaimsPost**](docs/ArtistClaimsAPI.md#artistclaimspost) | **POST** /artistClaims | Create single artistClaim.
*ArtistRolesAPI* | [**artistRolesIdGet**](docs/ArtistRolesAPI.md#artistrolesidget) | **GET** /artistRoles/{id} | Get single artistRole.
*ArtistSalesStatisticsAPI* | [**artistSalesStatisticsGet**](docs/ArtistSalesStatisticsAPI.md#artistsalesstatisticsget) | **GET** /artistSalesStatistics | Get multiple artistSalesStatistics.
*ArtistSalesStatisticsAPI* | [**artistSalesStatisticsIdRelationshipsArtistGet**](docs/ArtistSalesStatisticsAPI.md#artistsalesstatisticsidrelationshipsartistget) | **GET** /artistSalesStatistics/{id}/relationships/artist | Get artist relationship (\&quot;to-one\&quot;).
*ArtistSalesStatisticsAPI* | [**artistSalesStatisticsIdRelationshipsTopSellersGet**](docs/ArtistSalesStatisticsAPI.md#artistsalesstatisticsidrelationshipstopsellersget) | **GET** /artistSalesStatistics/{id}/relationships/topSellers | Get topSellers relationship (\&quot;to-many\&quot;).
*ArtistStreamsStatisticsAPI* | [**artistStreamsStatisticsGet**](docs/ArtistStreamsStatisticsAPI.md#artiststreamsstatisticsget) | **GET** /artistStreamsStatistics | Get multiple artistStreamsStatistics.
*ArtistStreamsStatisticsAPI* | [**artistStreamsStatisticsIdRelationshipsArtistGet**](docs/ArtistStreamsStatisticsAPI.md#artiststreamsstatisticsidrelationshipsartistget) | **GET** /artistStreamsStatistics/{id}/relationships/artist | Get artist relationship (\&quot;to-one\&quot;).
*ArtistStreamsStatisticsAPI* | [**artistStreamsStatisticsIdRelationshipsTopTracksGet**](docs/ArtistStreamsStatisticsAPI.md#artiststreamsstatisticsidrelationshipstoptracksget) | **GET** /artistStreamsStatistics/{id}/relationships/topTracks | Get topTracks relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsGet**](docs/ArtistsAPI.md#artistsget) | **GET** /artists | Get multiple artists.
*ArtistsAPI* | [**artistsIdGet**](docs/ArtistsAPI.md#artistsidget) | **GET** /artists/{id} | Get single artist.
*ArtistsAPI* | [**artistsIdPatch**](docs/ArtistsAPI.md#artistsidpatch) | **PATCH** /artists/{id} | Update single artist.
*ArtistsAPI* | [**artistsIdRelationshipsAlbumsGet**](docs/ArtistsAPI.md#artistsidrelationshipsalbumsget) | **GET** /artists/{id}/relationships/albums | Get albums relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsBannerArtGet**](docs/ArtistsAPI.md#artistsidrelationshipsbannerartget) | **GET** /artists/{id}/relationships/bannerArt | Get bannerArt relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsBannerArtPatch**](docs/ArtistsAPI.md#artistsidrelationshipsbannerartpatch) | **PATCH** /artists/{id}/relationships/bannerArt | Update bannerArt relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsBiographyGet**](docs/ArtistsAPI.md#artistsidrelationshipsbiographyget) | **GET** /artists/{id}/relationships/biography | Get biography relationship (\&quot;to-one\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsClaimStatusGet**](docs/ArtistsAPI.md#artistsidrelationshipsclaimstatusget) | **GET** /artists/{id}/relationships/claimStatus | Get claimStatus relationship (\&quot;to-one\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsFollowersGet**](docs/ArtistsAPI.md#artistsidrelationshipsfollowersget) | **GET** /artists/{id}/relationships/followers | Get followers relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsFollowingDelete**](docs/ArtistsAPI.md#artistsidrelationshipsfollowingdelete) | **DELETE** /artists/{id}/relationships/following | Delete from following relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsFollowingGet**](docs/ArtistsAPI.md#artistsidrelationshipsfollowingget) | **GET** /artists/{id}/relationships/following | Get following relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsFollowingPost**](docs/ArtistsAPI.md#artistsidrelationshipsfollowingpost) | **POST** /artists/{id}/relationships/following | Add to following relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsLogoArtGet**](docs/ArtistsAPI.md#artistsidrelationshipslogoartget) | **GET** /artists/{id}/relationships/logoArt | Get logoArt relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsLogoArtPatch**](docs/ArtistsAPI.md#artistsidrelationshipslogoartpatch) | **PATCH** /artists/{id}/relationships/logoArt | Update logoArt relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsOwnersGet**](docs/ArtistsAPI.md#artistsidrelationshipsownersget) | **GET** /artists/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsProfileArtGet**](docs/ArtistsAPI.md#artistsidrelationshipsprofileartget) | **GET** /artists/{id}/relationships/profileArt | Get profileArt relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsProfileArtPatch**](docs/ArtistsAPI.md#artistsidrelationshipsprofileartpatch) | **PATCH** /artists/{id}/relationships/profileArt | Update profileArt relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsRadioGet**](docs/ArtistsAPI.md#artistsidrelationshipsradioget) | **GET** /artists/{id}/relationships/radio | Get radio relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsRolesGet**](docs/ArtistsAPI.md#artistsidrelationshipsrolesget) | **GET** /artists/{id}/relationships/roles | Get roles relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsSimilarArtistsGet**](docs/ArtistsAPI.md#artistsidrelationshipssimilarartistsget) | **GET** /artists/{id}/relationships/similarArtists | Get similarArtists relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsTrackProvidersGet**](docs/ArtistsAPI.md#artistsidrelationshipstrackprovidersget) | **GET** /artists/{id}/relationships/trackProviders | Get trackProviders relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsTracksGet**](docs/ArtistsAPI.md#artistsidrelationshipstracksget) | **GET** /artists/{id}/relationships/tracks | Get tracks relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsIdRelationshipsVideosGet**](docs/ArtistsAPI.md#artistsidrelationshipsvideosget) | **GET** /artists/{id}/relationships/videos | Get videos relationship (\&quot;to-many\&quot;).
*ArtistsAPI* | [**artistsPost**](docs/ArtistsAPI.md#artistspost) | **POST** /artists | Create single artist.
*ArtworkLibrariesAPI* | [**artworkLibrariesGet**](docs/ArtworkLibrariesAPI.md#artworklibrariesget) | **GET** /artworkLibraries | Get multiple artworkLibraries.
*ArtworkLibrariesAPI* | [**artworkLibrariesIdGet**](docs/ArtworkLibrariesAPI.md#artworklibrariesidget) | **GET** /artworkLibraries/{id} | Get single artworkLibrarie.
*ArtworkLibrariesAPI* | [**artworkLibrariesIdRelationshipsArtworksGet**](docs/ArtworkLibrariesAPI.md#artworklibrariesidrelationshipsartworksget) | **GET** /artworkLibraries/{id}/relationships/artworks | Get artworks relationship (\&quot;to-many\&quot;).
*ArtworkLibrariesAPI* | [**artworkLibrariesIdRelationshipsRandomArtworkGet**](docs/ArtworkLibrariesAPI.md#artworklibrariesidrelationshipsrandomartworkget) | **GET** /artworkLibraries/{id}/relationships/randomArtwork | Get randomArtwork relationship (\&quot;to-one\&quot;).
*ArtworksAPI* | [**artworksGet**](docs/ArtworksAPI.md#artworksget) | **GET** /artworks | Get multiple artworks.
*ArtworksAPI* | [**artworksIdGet**](docs/ArtworksAPI.md#artworksidget) | **GET** /artworks/{id} | Get single artwork.
*ArtworksAPI* | [**artworksIdRelationshipsOwnersGet**](docs/ArtworksAPI.md#artworksidrelationshipsownersget) | **GET** /artworks/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ArtworksAPI* | [**artworksPost**](docs/ArtworksAPI.md#artworkspost) | **POST** /artworks | Create single artwork.
*CatalogSubscriptionProductsAPI* | [**catalogSubscriptionProductsGet**](docs/CatalogSubscriptionProductsAPI.md#catalogsubscriptionproductsget) | **GET** /catalogSubscriptionProducts | Get multiple catalogSubscriptionProducts.
*CatalogSubscriptionProductsAPI* | [**catalogSubscriptionProductsIdRelationshipsPriceConfigurationsGet**](docs/CatalogSubscriptionProductsAPI.md#catalogsubscriptionproductsidrelationshipspriceconfigurationsget) | **GET** /catalogSubscriptionProducts/{id}/relationships/priceConfigurations | Get priceConfigurations relationship (\&quot;to-many\&quot;).
*ClientCertificatesAPI* | [**clientCertificatesIdGet**](docs/ClientCertificatesAPI.md#clientcertificatesidget) | **GET** /clientCertificates/{id} | Get single clientCertificate.
*ClientCertificatesAPI* | [**clientCertificatesIdRelationshipsOwnersGet**](docs/ClientCertificatesAPI.md#clientcertificatesidrelationshipsownersget) | **GET** /clientCertificates/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ClientCertificatesAPI* | [**clientCertificatesPost**](docs/ClientCertificatesAPI.md#clientcertificatespost) | **POST** /clientCertificates | Create single clientCertificate.
*ClientsAPI* | [**clientsGet**](docs/ClientsAPI.md#clientsget) | **GET** /clients | Get multiple clients.
*ClientsAPI* | [**clientsIdDelete**](docs/ClientsAPI.md#clientsiddelete) | **DELETE** /clients/{id} | Delete single client.
*ClientsAPI* | [**clientsIdGet**](docs/ClientsAPI.md#clientsidget) | **GET** /clients/{id} | Get single client.
*ClientsAPI* | [**clientsIdPatch**](docs/ClientsAPI.md#clientsidpatch) | **PATCH** /clients/{id} | Update single client.
*ClientsAPI* | [**clientsIdRelationshipsCertificatesGet**](docs/ClientsAPI.md#clientsidrelationshipscertificatesget) | **GET** /clients/{id}/relationships/certificates | Get certificates relationship (\&quot;to-many\&quot;).
*ClientsAPI* | [**clientsIdRelationshipsOwnersGet**](docs/ClientsAPI.md#clientsidrelationshipsownersget) | **GET** /clients/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ClientsAPI* | [**clientsPost**](docs/ClientsAPI.md#clientspost) | **POST** /clients | Create single client.
*CollaborationInviteRedemptionsAPI* | [**collaborationInviteRedemptionsPost**](docs/CollaborationInviteRedemptionsAPI.md#collaborationinviteredemptionspost) | **POST** /collaborationInviteRedemptions | Create single collaborationInviteRedemption.
*CollaborationInvitesAPI* | [**collaborationInvitesGet**](docs/CollaborationInvitesAPI.md#collaborationinvitesget) | **GET** /collaborationInvites | Get multiple collaborationInvites.
*CollaborationInvitesAPI* | [**collaborationInvitesIdDelete**](docs/CollaborationInvitesAPI.md#collaborationinvitesiddelete) | **DELETE** /collaborationInvites/{id} | Delete single collaborationInvite.
*CollaborationInvitesAPI* | [**collaborationInvitesIdGet**](docs/CollaborationInvitesAPI.md#collaborationinvitesidget) | **GET** /collaborationInvites/{id} | Get single collaborationInvite.
*CollaborationInvitesAPI* | [**collaborationInvitesIdRelationshipsOwnersGet**](docs/CollaborationInvitesAPI.md#collaborationinvitesidrelationshipsownersget) | **GET** /collaborationInvites/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*CollaborationInvitesAPI* | [**collaborationInvitesIdRelationshipsSubjectGet**](docs/CollaborationInvitesAPI.md#collaborationinvitesidrelationshipssubjectget) | **GET** /collaborationInvites/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*CollaborationInvitesAPI* | [**collaborationInvitesPost**](docs/CollaborationInvitesAPI.md#collaborationinvitespost) | **POST** /collaborationInvites | Create single collaborationInvite.
*CommentSummariesAPI* | [**commentSummariesGet**](docs/CommentSummariesAPI.md#commentsummariesget) | **GET** /commentSummaries | Get multiple commentSummaries.
*CommentSummariesAPI* | [**commentSummariesIdRelationshipsSubjectGet**](docs/CommentSummariesAPI.md#commentsummariesidrelationshipssubjectget) | **GET** /commentSummaries/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*CommentsAPI* | [**commentsGet**](docs/CommentsAPI.md#commentsget) | **GET** /comments | Get multiple comments.
*CommentsAPI* | [**commentsIdDelete**](docs/CommentsAPI.md#commentsiddelete) | **DELETE** /comments/{id} | Delete single comment.
*CommentsAPI* | [**commentsIdGet**](docs/CommentsAPI.md#commentsidget) | **GET** /comments/{id} | Get single comment.
*CommentsAPI* | [**commentsIdPatch**](docs/CommentsAPI.md#commentsidpatch) | **PATCH** /comments/{id} | Update single comment.
*CommentsAPI* | [**commentsIdRelationshipsAuthorGet**](docs/CommentsAPI.md#commentsidrelationshipsauthorget) | **GET** /comments/{id}/relationships/author | Get author relationship (\&quot;to-one\&quot;).
*CommentsAPI* | [**commentsIdRelationshipsCommentSummaryGet**](docs/CommentsAPI.md#commentsidrelationshipscommentsummaryget) | **GET** /comments/{id}/relationships/commentSummary | Get commentSummary relationship (\&quot;to-one\&quot;).
*CommentsAPI* | [**commentsIdRelationshipsOwnersGet**](docs/CommentsAPI.md#commentsidrelationshipsownersget) | **GET** /comments/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*CommentsAPI* | [**commentsIdRelationshipsReactionSummaryGet**](docs/CommentsAPI.md#commentsidrelationshipsreactionsummaryget) | **GET** /comments/{id}/relationships/reactionSummary | Get reactionSummary relationship (\&quot;to-one\&quot;).
*CommentsAPI* | [**commentsIdRelationshipsRootSubjectGet**](docs/CommentsAPI.md#commentsidrelationshipsrootsubjectget) | **GET** /comments/{id}/relationships/rootSubject | Get rootSubject relationship (\&quot;to-one\&quot;).
*CommentsAPI* | [**commentsIdRelationshipsSubjectGet**](docs/CommentsAPI.md#commentsidrelationshipssubjectget) | **GET** /comments/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*CommentsAPI* | [**commentsPost**](docs/CommentsAPI.md#commentspost) | **POST** /comments | Create single comment.
*ContentClaimsAPI* | [**contentClaimsGet**](docs/ContentClaimsAPI.md#contentclaimsget) | **GET** /contentClaims | Get multiple contentClaims.
*ContentClaimsAPI* | [**contentClaimsIdGet**](docs/ContentClaimsAPI.md#contentclaimsidget) | **GET** /contentClaims/{id} | Get single contentClaim.
*ContentClaimsAPI* | [**contentClaimsIdRelationshipsClaimedResourceGet**](docs/ContentClaimsAPI.md#contentclaimsidrelationshipsclaimedresourceget) | **GET** /contentClaims/{id}/relationships/claimedResource | Get claimedResource relationship (\&quot;to-one\&quot;).
*ContentClaimsAPI* | [**contentClaimsIdRelationshipsClaimingArtistGet**](docs/ContentClaimsAPI.md#contentclaimsidrelationshipsclaimingartistget) | **GET** /contentClaims/{id}/relationships/claimingArtist | Get claimingArtist relationship (\&quot;to-one\&quot;).
*ContentClaimsAPI* | [**contentClaimsIdRelationshipsOwnersGet**](docs/ContentClaimsAPI.md#contentclaimsidrelationshipsownersget) | **GET** /contentClaims/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ContentClaimsAPI* | [**contentClaimsPost**](docs/ContentClaimsAPI.md#contentclaimspost) | **POST** /contentClaims | Create single contentClaim.
*CreditsAPI* | [**creditsIdGet**](docs/CreditsAPI.md#creditsidget) | **GET** /credits/{id} | Get single credit.
*CreditsAPI* | [**creditsIdRelationshipsArtistGet**](docs/CreditsAPI.md#creditsidrelationshipsartistget) | **GET** /credits/{id}/relationships/artist | Get artist relationship (\&quot;to-one\&quot;).
*CreditsAPI* | [**creditsIdRelationshipsCategoryGet**](docs/CreditsAPI.md#creditsidrelationshipscategoryget) | **GET** /credits/{id}/relationships/category | Get category relationship (\&quot;to-one\&quot;).
*DownloadsAPI* | [**downloadsGet**](docs/DownloadsAPI.md#downloadsget) | **GET** /downloads | Get multiple downloads.
*DownloadsAPI* | [**downloadsIdGet**](docs/DownloadsAPI.md#downloadsidget) | **GET** /downloads/{id} | Get single download.
*DownloadsAPI* | [**downloadsIdRelationshipsOwnersGet**](docs/DownloadsAPI.md#downloadsidrelationshipsownersget) | **GET** /downloads/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*DspSharingLinksAPI* | [**dspSharingLinksGet**](docs/DspSharingLinksAPI.md#dspsharinglinksget) | **GET** /dspSharingLinks | Get multiple dspSharingLinks.
*DspSharingLinksAPI* | [**dspSharingLinksIdRelationshipsSubjectGet**](docs/DspSharingLinksAPI.md#dspsharinglinksidrelationshipssubjectget) | **GET** /dspSharingLinks/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*DynamicModulesAPI* | [**dynamicModulesGet**](docs/DynamicModulesAPI.md#dynamicmodulesget) | **GET** /dynamicModules | Get multiple dynamicModules.
*DynamicModulesAPI* | [**dynamicModulesIdGet**](docs/DynamicModulesAPI.md#dynamicmodulesidget) | **GET** /dynamicModules/{id} | Get single dynamicModule.
*DynamicModulesAPI* | [**dynamicModulesIdRelationshipsItemsGet**](docs/DynamicModulesAPI.md#dynamicmodulesidrelationshipsitemsget) | **GET** /dynamicModules/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*DynamicModulesAPI* | [**dynamicModulesIdRelationshipsSeedItemGet**](docs/DynamicModulesAPI.md#dynamicmodulesidrelationshipsseeditemget) | **GET** /dynamicModules/{id}/relationships/seedItem | Get seedItem relationship (\&quot;to-one\&quot;).
*DynamicPagesAPI* | [**dynamicPagesGet**](docs/DynamicPagesAPI.md#dynamicpagesget) | **GET** /dynamicPages | Get multiple dynamicPages.
*DynamicPagesAPI* | [**dynamicPagesIdRelationshipsModulesGet**](docs/DynamicPagesAPI.md#dynamicpagesidrelationshipsmodulesget) | **GET** /dynamicPages/{id}/relationships/modules | Get modules relationship (\&quot;to-many\&quot;).
*DynamicPagesAPI* | [**dynamicPagesIdRelationshipsSubjectGet**](docs/DynamicPagesAPI.md#dynamicpagesidrelationshipssubjectget) | **GET** /dynamicPages/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*EditorialPromotionsAPI* | [**editorialPromotionsIdRelationshipsCoverArtGet**](docs/EditorialPromotionsAPI.md#editorialpromotionsidrelationshipscoverartget) | **GET** /editorialPromotions/{id}/relationships/coverArt | Get coverArt relationship (\&quot;to-many\&quot;).
*EditorialPromotionsAPI* | [**editorialPromotionsIdRelationshipsSubjectGet**](docs/EditorialPromotionsAPI.md#editorialpromotionsidrelationshipssubjectget) | **GET** /editorialPromotions/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*FolderItemsAPI* | [**folderItemsGet**](docs/FolderItemsAPI.md#folderitemsget) | **GET** /folderItems | Get multiple folderItems.
*FolderItemsAPI* | [**folderItemsIdDelete**](docs/FolderItemsAPI.md#folderitemsiddelete) | **DELETE** /folderItems/{id} | Delete single folderItem.
*FolderItemsAPI* | [**folderItemsIdGet**](docs/FolderItemsAPI.md#folderitemsidget) | **GET** /folderItems/{id} | Get single folderItem.
*FolderItemsAPI* | [**folderItemsIdRelationshipsBreadcrumbGet**](docs/FolderItemsAPI.md#folderitemsidrelationshipsbreadcrumbget) | **GET** /folderItems/{id}/relationships/breadcrumb | Get breadcrumb relationship (\&quot;to-many\&quot;).
*FolderItemsAPI* | [**folderItemsIdRelationshipsOwnersGet**](docs/FolderItemsAPI.md#folderitemsidrelationshipsownersget) | **GET** /folderItems/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*FolderItemsAPI* | [**folderItemsIdRelationshipsParentGet**](docs/FolderItemsAPI.md#folderitemsidrelationshipsparentget) | **GET** /folderItems/{id}/relationships/parent | Get parent relationship (\&quot;to-one\&quot;).
*FolderItemsAPI* | [**folderItemsIdRelationshipsParentPatch**](docs/FolderItemsAPI.md#folderitemsidrelationshipsparentpatch) | **PATCH** /folderItems/{id}/relationships/parent | Update parent relationship (\&quot;to-one\&quot;).
*FolderItemsAPI* | [**folderItemsIdRelationshipsSharingSummaryGet**](docs/FolderItemsAPI.md#folderitemsidrelationshipssharingsummaryget) | **GET** /folderItems/{id}/relationships/sharingSummary | Get sharingSummary relationship (\&quot;to-one\&quot;).
*FolderItemsAPI* | [**folderItemsIdRelationshipsSubjectGet**](docs/FolderItemsAPI.md#folderitemsidrelationshipssubjectget) | **GET** /folderItems/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*FolderItemsAPI* | [**folderItemsPost**](docs/FolderItemsAPI.md#folderitemspost) | **POST** /folderItems | Create single folderItem.
*FoldersAPI* | [**foldersGet**](docs/FoldersAPI.md#foldersget) | **GET** /folders | Get multiple folders.
*FoldersAPI* | [**foldersIdDelete**](docs/FoldersAPI.md#foldersiddelete) | **DELETE** /folders/{id} | Delete single folder.
*FoldersAPI* | [**foldersIdGet**](docs/FoldersAPI.md#foldersidget) | **GET** /folders/{id} | Get single folder.
*FoldersAPI* | [**foldersIdPatch**](docs/FoldersAPI.md#foldersidpatch) | **PATCH** /folders/{id} | Update single folder.
*FoldersAPI* | [**foldersIdRelationshipsChildrenGet**](docs/FoldersAPI.md#foldersidrelationshipschildrenget) | **GET** /folders/{id}/relationships/children | Get children relationship (\&quot;to-many\&quot;).
*FoldersAPI* | [**foldersIdRelationshipsLocationGet**](docs/FoldersAPI.md#foldersidrelationshipslocationget) | **GET** /folders/{id}/relationships/location | Get location relationship (\&quot;to-one\&quot;).
*FoldersAPI* | [**foldersIdRelationshipsOwnersGet**](docs/FoldersAPI.md#foldersidrelationshipsownersget) | **GET** /folders/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*FoldersAPI* | [**foldersIdRelationshipsParentGet**](docs/FoldersAPI.md#foldersidrelationshipsparentget) | **GET** /folders/{id}/relationships/parent | Get parent relationship (\&quot;to-one\&quot;).
*FoldersAPI* | [**foldersIdRelationshipsPreviewGet**](docs/FoldersAPI.md#foldersidrelationshipspreviewget) | **GET** /folders/{id}/relationships/preview | Get preview relationship (\&quot;to-many\&quot;).
*FoldersAPI* | [**foldersPost**](docs/FoldersAPI.md#folderspost) | **POST** /folders | Create single folder.
*GenresAPI* | [**genresGet**](docs/GenresAPI.md#genresget) | **GET** /genres | Get multiple genres.
*GenresAPI* | [**genresIdGet**](docs/GenresAPI.md#genresidget) | **GET** /genres/{id} | Get single genre.
*GroupsAPI* | [**groupsGet**](docs/GroupsAPI.md#groupsget) | **GET** /groups | Get multiple groups.
*GroupsAPI* | [**groupsIdGet**](docs/GroupsAPI.md#groupsidget) | **GET** /groups/{id} | Get single group.
*InstallationsAPI* | [**installationsGet**](docs/InstallationsAPI.md#installationsget) | **GET** /installations | Get multiple installations.
*InstallationsAPI* | [**installationsIdGet**](docs/InstallationsAPI.md#installationsidget) | **GET** /installations/{id} | Get single installation.
*InstallationsAPI* | [**installationsIdRelationshipsOfflineInventoryDelete**](docs/InstallationsAPI.md#installationsidrelationshipsofflineinventorydelete) | **DELETE** /installations/{id}/relationships/offlineInventory | Delete from offlineInventory relationship (\&quot;to-many\&quot;).
*InstallationsAPI* | [**installationsIdRelationshipsOfflineInventoryGet**](docs/InstallationsAPI.md#installationsidrelationshipsofflineinventoryget) | **GET** /installations/{id}/relationships/offlineInventory | Get offlineInventory relationship (\&quot;to-many\&quot;).
*InstallationsAPI* | [**installationsIdRelationshipsOfflineInventoryPost**](docs/InstallationsAPI.md#installationsidrelationshipsofflineinventorypost) | **POST** /installations/{id}/relationships/offlineInventory | Add to offlineInventory relationship (\&quot;to-many\&quot;).
*InstallationsAPI* | [**installationsIdRelationshipsOwnersGet**](docs/InstallationsAPI.md#installationsidrelationshipsownersget) | **GET** /installations/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*InstallationsAPI* | [**installationsPost**](docs/InstallationsAPI.md#installationspost) | **POST** /installations | Create single installation.
*LyricsAPI* | [**lyricsIdDelete**](docs/LyricsAPI.md#lyricsiddelete) | **DELETE** /lyrics/{id} | Delete single lyric.
*LyricsAPI* | [**lyricsIdGet**](docs/LyricsAPI.md#lyricsidget) | **GET** /lyrics/{id} | Get single lyric.
*LyricsAPI* | [**lyricsIdPatch**](docs/LyricsAPI.md#lyricsidpatch) | **PATCH** /lyrics/{id} | Update single lyric.
*LyricsAPI* | [**lyricsIdRelationshipsOwnersGet**](docs/LyricsAPI.md#lyricsidrelationshipsownersget) | **GET** /lyrics/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*LyricsAPI* | [**lyricsIdRelationshipsTrackGet**](docs/LyricsAPI.md#lyricsidrelationshipstrackget) | **GET** /lyrics/{id}/relationships/track | Get track relationship (\&quot;to-one\&quot;).
*LyricsAPI* | [**lyricsPost**](docs/LyricsAPI.md#lyricspost) | **POST** /lyrics | Create single lyric.
*ManualArtistClaimsAPI* | [**manualArtistClaimsPost**](docs/ManualArtistClaimsAPI.md#manualartistclaimspost) | **POST** /manualArtistClaims | Create single manualArtistClaim.
*OfflineTasksAPI* | [**offlineTasksGet**](docs/OfflineTasksAPI.md#offlinetasksget) | **GET** /offlineTasks | Get multiple offlineTasks.
*OfflineTasksAPI* | [**offlineTasksIdGet**](docs/OfflineTasksAPI.md#offlinetasksidget) | **GET** /offlineTasks/{id} | Get single offlineTask.
*OfflineTasksAPI* | [**offlineTasksIdPatch**](docs/OfflineTasksAPI.md#offlinetasksidpatch) | **PATCH** /offlineTasks/{id} | Update single offlineTask.
*OfflineTasksAPI* | [**offlineTasksIdRelationshipsCollectionGet**](docs/OfflineTasksAPI.md#offlinetasksidrelationshipscollectionget) | **GET** /offlineTasks/{id}/relationships/collection | Get collection relationship (\&quot;to-one\&quot;).
*OfflineTasksAPI* | [**offlineTasksIdRelationshipsItemGet**](docs/OfflineTasksAPI.md#offlinetasksidrelationshipsitemget) | **GET** /offlineTasks/{id}/relationships/item | Get item relationship (\&quot;to-one\&quot;).
*OfflineTasksAPI* | [**offlineTasksIdRelationshipsOwnersGet**](docs/OfflineTasksAPI.md#offlinetasksidrelationshipsownersget) | **GET** /offlineTasks/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*PlayQueuesAPI* | [**playQueuesGet**](docs/PlayQueuesAPI.md#playqueuesget) | **GET** /playQueues | Get multiple playQueues.
*PlayQueuesAPI* | [**playQueuesIdDelete**](docs/PlayQueuesAPI.md#playqueuesiddelete) | **DELETE** /playQueues/{id} | Delete single playQueue.
*PlayQueuesAPI* | [**playQueuesIdGet**](docs/PlayQueuesAPI.md#playqueuesidget) | **GET** /playQueues/{id} | Get single playQueue.
*PlayQueuesAPI* | [**playQueuesIdPatch**](docs/PlayQueuesAPI.md#playqueuesidpatch) | **PATCH** /playQueues/{id} | Update single playQueue.
*PlayQueuesAPI* | [**playQueuesIdRelationshipsChangeEventStreamGet**](docs/PlayQueuesAPI.md#playqueuesidrelationshipschangeeventstreamget) | **GET** /playQueues/{id}/relationships/changeEventStream | Get changeEventStream relationship (\&quot;to-one\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsCurrentGet**](docs/PlayQueuesAPI.md#playqueuesidrelationshipscurrentget) | **GET** /playQueues/{id}/relationships/current | Get current relationship (\&quot;to-one\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsCurrentPatch**](docs/PlayQueuesAPI.md#playqueuesidrelationshipscurrentpatch) | **PATCH** /playQueues/{id}/relationships/current | Update current relationship (\&quot;to-one\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsFutureDelete**](docs/PlayQueuesAPI.md#playqueuesidrelationshipsfuturedelete) | **DELETE** /playQueues/{id}/relationships/future | Delete from future relationship (\&quot;to-many\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsFutureGet**](docs/PlayQueuesAPI.md#playqueuesidrelationshipsfutureget) | **GET** /playQueues/{id}/relationships/future | Get future relationship (\&quot;to-many\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsFuturePatch**](docs/PlayQueuesAPI.md#playqueuesidrelationshipsfuturepatch) | **PATCH** /playQueues/{id}/relationships/future | Update future relationship (\&quot;to-many\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsFuturePost**](docs/PlayQueuesAPI.md#playqueuesidrelationshipsfuturepost) | **POST** /playQueues/{id}/relationships/future | Add to future relationship (\&quot;to-many\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsOwnersGet**](docs/PlayQueuesAPI.md#playqueuesidrelationshipsownersget) | **GET** /playQueues/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*PlayQueuesAPI* | [**playQueuesIdRelationshipsPastGet**](docs/PlayQueuesAPI.md#playqueuesidrelationshipspastget) | **GET** /playQueues/{id}/relationships/past | Get past relationship (\&quot;to-many\&quot;).
*PlayQueuesAPI* | [**playQueuesPost**](docs/PlayQueuesAPI.md#playqueuespost) | **POST** /playQueues | Create single playQueue.
*PlaylistGenerationSchedulesAPI* | [**playlistGenerationSchedulesGet**](docs/PlaylistGenerationSchedulesAPI.md#playlistgenerationschedulesget) | **GET** /playlistGenerationSchedules | Get multiple playlistGenerationSchedules.
*PlaylistGenerationSchedulesAPI* | [**playlistGenerationSchedulesIdDelete**](docs/PlaylistGenerationSchedulesAPI.md#playlistgenerationschedulesiddelete) | **DELETE** /playlistGenerationSchedules/{id} | Delete single playlistGenerationSchedule.
*PlaylistGenerationSchedulesAPI* | [**playlistGenerationSchedulesIdGet**](docs/PlaylistGenerationSchedulesAPI.md#playlistgenerationschedulesidget) | **GET** /playlistGenerationSchedules/{id} | Get single playlistGenerationSchedule.
*PlaylistGenerationSchedulesAPI* | [**playlistGenerationSchedulesIdPatch**](docs/PlaylistGenerationSchedulesAPI.md#playlistgenerationschedulesidpatch) | **PATCH** /playlistGenerationSchedules/{id} | Update single playlistGenerationSchedule.
*PlaylistGenerationSchedulesAPI* | [**playlistGenerationSchedulesIdRelationshipsPlaylistGet**](docs/PlaylistGenerationSchedulesAPI.md#playlistgenerationschedulesidrelationshipsplaylistget) | **GET** /playlistGenerationSchedules/{id}/relationships/playlist | Get playlist relationship (\&quot;to-one\&quot;).
*PlaylistGenerationSchedulesAPI* | [**playlistGenerationSchedulesPost**](docs/PlaylistGenerationSchedulesAPI.md#playlistgenerationschedulespost) | **POST** /playlistGenerationSchedules | Create single playlistGenerationSchedule.
*PlaylistGenerationsAPI* | [**playlistGenerationsGet**](docs/PlaylistGenerationsAPI.md#playlistgenerationsget) | **GET** /playlistGenerations | Get multiple playlistGenerations.
*PlaylistGenerationsAPI* | [**playlistGenerationsIdGet**](docs/PlaylistGenerationsAPI.md#playlistgenerationsidget) | **GET** /playlistGenerations/{id} | Get single playlistGeneration.
*PlaylistGenerationsAPI* | [**playlistGenerationsIdRelationshipsBaseGenerationGet**](docs/PlaylistGenerationsAPI.md#playlistgenerationsidrelationshipsbasegenerationget) | **GET** /playlistGenerations/{id}/relationships/baseGeneration | Get baseGeneration relationship (\&quot;to-one\&quot;).
*PlaylistGenerationsAPI* | [**playlistGenerationsIdRelationshipsPlaylistGet**](docs/PlaylistGenerationsAPI.md#playlistgenerationsidrelationshipsplaylistget) | **GET** /playlistGenerations/{id}/relationships/playlist | Get playlist relationship (\&quot;to-one\&quot;).
*PlaylistGenerationsAPI* | [**playlistGenerationsIdRelationshipsTrackPreferencesDelete**](docs/PlaylistGenerationsAPI.md#playlistgenerationsidrelationshipstrackpreferencesdelete) | **DELETE** /playlistGenerations/{id}/relationships/trackPreferences | Delete from trackPreferences relationship (\&quot;to-many\&quot;).
*PlaylistGenerationsAPI* | [**playlistGenerationsIdRelationshipsTrackPreferencesGet**](docs/PlaylistGenerationsAPI.md#playlistgenerationsidrelationshipstrackpreferencesget) | **GET** /playlistGenerations/{id}/relationships/trackPreferences | Get trackPreferences relationship (\&quot;to-many\&quot;).
*PlaylistGenerationsAPI* | [**playlistGenerationsIdRelationshipsTrackPreferencesPatch**](docs/PlaylistGenerationsAPI.md#playlistgenerationsidrelationshipstrackpreferencespatch) | **PATCH** /playlistGenerations/{id}/relationships/trackPreferences | Update trackPreferences relationship (\&quot;to-many\&quot;).
*PlaylistGenerationsAPI* | [**playlistGenerationsIdRelationshipsTrackPreferencesPost**](docs/PlaylistGenerationsAPI.md#playlistgenerationsidrelationshipstrackpreferencespost) | **POST** /playlistGenerations/{id}/relationships/trackPreferences | Add to trackPreferences relationship (\&quot;to-many\&quot;).
*PlaylistGenerationsAPI* | [**playlistGenerationsPost**](docs/PlaylistGenerationsAPI.md#playlistgenerationspost) | **POST** /playlistGenerations | Create single playlistGeneration.
*PlaylistsAPI* | [**playlistsGet**](docs/PlaylistsAPI.md#playlistsget) | **GET** /playlists | Get multiple playlists.
*PlaylistsAPI* | [**playlistsIdDelete**](docs/PlaylistsAPI.md#playlistsiddelete) | **DELETE** /playlists/{id} | Delete single playlist.
*PlaylistsAPI* | [**playlistsIdGet**](docs/PlaylistsAPI.md#playlistsidget) | **GET** /playlists/{id} | Get single playlist.
*PlaylistsAPI* | [**playlistsIdPatch**](docs/PlaylistsAPI.md#playlistsidpatch) | **PATCH** /playlists/{id} | Update single playlist.
*PlaylistsAPI* | [**playlistsIdRelationshipsCollaboratorProfilesDelete**](docs/PlaylistsAPI.md#playlistsidrelationshipscollaboratorprofilesdelete) | **DELETE** /playlists/{id}/relationships/collaboratorProfiles | Delete from collaboratorProfiles relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsCollaboratorProfilesGet**](docs/PlaylistsAPI.md#playlistsidrelationshipscollaboratorprofilesget) | **GET** /playlists/{id}/relationships/collaboratorProfiles | Get collaboratorProfiles relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsCollaboratorsGet**](docs/PlaylistsAPI.md#playlistsidrelationshipscollaboratorsget) | **GET** /playlists/{id}/relationships/collaborators | Get collaborators relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsCoverArtGet**](docs/PlaylistsAPI.md#playlistsidrelationshipscoverartget) | **GET** /playlists/{id}/relationships/coverArt | Get coverArt relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsCoverArtPatch**](docs/PlaylistsAPI.md#playlistsidrelationshipscoverartpatch) | **PATCH** /playlists/{id}/relationships/coverArt | Update coverArt relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsCuratorsGet**](docs/PlaylistsAPI.md#playlistsidrelationshipscuratorsget) | **GET** /playlists/{id}/relationships/curators | Get curators relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsItemsDelete**](docs/PlaylistsAPI.md#playlistsidrelationshipsitemsdelete) | **DELETE** /playlists/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsItemsGet**](docs/PlaylistsAPI.md#playlistsidrelationshipsitemsget) | **GET** /playlists/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsItemsPatch**](docs/PlaylistsAPI.md#playlistsidrelationshipsitemspatch) | **PATCH** /playlists/{id}/relationships/items | Update items relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsItemsPost**](docs/PlaylistsAPI.md#playlistsidrelationshipsitemspost) | **POST** /playlists/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsOwnerProfilesGet**](docs/PlaylistsAPI.md#playlistsidrelationshipsownerprofilesget) | **GET** /playlists/{id}/relationships/ownerProfiles | Get ownerProfiles relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsOwnersGet**](docs/PlaylistsAPI.md#playlistsidrelationshipsownersget) | **GET** /playlists/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsIdRelationshipsSuggestedCoverArtsGet**](docs/PlaylistsAPI.md#playlistsidrelationshipssuggestedcoverartsget) | **GET** /playlists/{id}/relationships/suggestedCoverArts | Get suggestedCoverArts relationship (\&quot;to-many\&quot;).
*PlaylistsAPI* | [**playlistsPost**](docs/PlaylistsAPI.md#playlistspost) | **POST** /playlists | Create single playlist.
*PriceConfigurationsAPI* | [**priceConfigurationsGet**](docs/PriceConfigurationsAPI.md#priceconfigurationsget) | **GET** /priceConfigurations | Get multiple priceConfigurations.
*PriceConfigurationsAPI* | [**priceConfigurationsIdGet**](docs/PriceConfigurationsAPI.md#priceconfigurationsidget) | **GET** /priceConfigurations/{id} | Get single priceConfiguration.
*PriceConfigurationsAPI* | [**priceConfigurationsPost**](docs/PriceConfigurationsAPI.md#priceconfigurationspost) | **POST** /priceConfigurations | Create single priceConfiguration.
*ProviderOwnersAPI* | [**providerOwnersGet**](docs/ProviderOwnersAPI.md#providerownersget) | **GET** /providerOwners | Get multiple providerOwners.
*ProviderOwnersAPI* | [**providerOwnersIdRelationshipsOwnersGet**](docs/ProviderOwnersAPI.md#providerownersidrelationshipsownersget) | **GET** /providerOwners/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ProviderOwnersAPI* | [**providerOwnersIdRelationshipsProviderGet**](docs/ProviderOwnersAPI.md#providerownersidrelationshipsproviderget) | **GET** /providerOwners/{id}/relationships/provider | Get provider relationship (\&quot;to-one\&quot;).
*ProviderProductInfosAPI* | [**providerProductInfosGet**](docs/ProviderProductInfosAPI.md#providerproductinfosget) | **GET** /providerProductInfos | Get multiple providerProductInfos.
*ProviderProductInfosAPI* | [**providerProductInfosIdRelationshipsProviderGet**](docs/ProviderProductInfosAPI.md#providerproductinfosidrelationshipsproviderget) | **GET** /providerProductInfos/{id}/relationships/provider | Get provider relationship (\&quot;to-one\&quot;).
*ProviderProductInfosAPI* | [**providerProductInfosIdRelationshipsSubjectGet**](docs/ProviderProductInfosAPI.md#providerproductinfosidrelationshipssubjectget) | **GET** /providerProductInfos/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*ProvidersAPI* | [**providersIdGet**](docs/ProvidersAPI.md#providersidget) | **GET** /providers/{id} | Get single provider.
*PurchasesAPI* | [**purchasesGet**](docs/PurchasesAPI.md#purchasesget) | **GET** /purchases | Get multiple purchases.
*PurchasesAPI* | [**purchasesIdRelationshipsOwnersGet**](docs/PurchasesAPI.md#purchasesidrelationshipsownersget) | **GET** /purchases/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*PurchasesAPI* | [**purchasesIdRelationshipsSubjectGet**](docs/PurchasesAPI.md#purchasesidrelationshipssubjectget) | **GET** /purchases/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*ReactionSummariesAPI* | [**reactionSummariesGet**](docs/ReactionSummariesAPI.md#reactionsummariesget) | **GET** /reactionSummaries | Get multiple reactionSummaries.
*ReactionSummariesAPI* | [**reactionSummariesIdRelationshipsSubjectGet**](docs/ReactionSummariesAPI.md#reactionsummariesidrelationshipssubjectget) | **GET** /reactionSummaries/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*ReactionsAPI* | [**reactionsGet**](docs/ReactionsAPI.md#reactionsget) | **GET** /reactions | Get multiple reactions.
*ReactionsAPI* | [**reactionsIdDelete**](docs/ReactionsAPI.md#reactionsiddelete) | **DELETE** /reactions/{id} | Delete single reaction.
*ReactionsAPI* | [**reactionsIdRelationshipsAuthorGet**](docs/ReactionsAPI.md#reactionsidrelationshipsauthorget) | **GET** /reactions/{id}/relationships/author | Get author relationship (\&quot;to-one\&quot;).
*ReactionsAPI* | [**reactionsIdRelationshipsOwnersGet**](docs/ReactionsAPI.md#reactionsidrelationshipsownersget) | **GET** /reactions/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ReactionsAPI* | [**reactionsIdRelationshipsSubjectGet**](docs/ReactionsAPI.md#reactionsidrelationshipssubjectget) | **GET** /reactions/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*ReactionsAPI* | [**reactionsPost**](docs/ReactionsAPI.md#reactionspost) | **POST** /reactions | Create single reaction.
*ResourceGrantInvitationsAPI* | [**resourceGrantInvitationsGet**](docs/ResourceGrantInvitationsAPI.md#resourcegrantinvitationsget) | **GET** /resourceGrantInvitations | Get multiple resourceGrantInvitations.
*ResourceGrantInvitationsAPI* | [**resourceGrantInvitationsIdDelete**](docs/ResourceGrantInvitationsAPI.md#resourcegrantinvitationsiddelete) | **DELETE** /resourceGrantInvitations/{id} | Delete single resourceGrantInvitation.
*ResourceGrantInvitationsAPI* | [**resourceGrantInvitationsIdGet**](docs/ResourceGrantInvitationsAPI.md#resourcegrantinvitationsidget) | **GET** /resourceGrantInvitations/{id} | Get single resourceGrantInvitation.
*ResourceGrantInvitationsAPI* | [**resourceGrantInvitationsIdRelationshipsOwnersGet**](docs/ResourceGrantInvitationsAPI.md#resourcegrantinvitationsidrelationshipsownersget) | **GET** /resourceGrantInvitations/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*ResourceGrantInvitationsAPI* | [**resourceGrantInvitationsIdRelationshipsPreviewGrantGet**](docs/ResourceGrantInvitationsAPI.md#resourcegrantinvitationsidrelationshipspreviewgrantget) | **GET** /resourceGrantInvitations/{id}/relationships/previewGrant | Get previewGrant relationship (\&quot;to-one\&quot;).
*ResourceGrantInvitationsAPI* | [**resourceGrantInvitationsIdRelationshipsSubjectGet**](docs/ResourceGrantInvitationsAPI.md#resourcegrantinvitationsidrelationshipssubjectget) | **GET** /resourceGrantInvitations/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*ResourceGrantInvitationsAPI* | [**resourceGrantInvitationsPost**](docs/ResourceGrantInvitationsAPI.md#resourcegrantinvitationspost) | **POST** /resourceGrantInvitations | Create single resourceGrantInvitation.
*ResourceGrantsAPI* | [**resourceGrantsGet**](docs/ResourceGrantsAPI.md#resourcegrantsget) | **GET** /resourceGrants | Get multiple resourceGrants.
*ResourceGrantsAPI* | [**resourceGrantsIdDelete**](docs/ResourceGrantsAPI.md#resourcegrantsiddelete) | **DELETE** /resourceGrants/{id} | Delete single resourceGrant.
*ResourceGrantsAPI* | [**resourceGrantsIdGet**](docs/ResourceGrantsAPI.md#resourcegrantsidget) | **GET** /resourceGrants/{id} | Get single resourceGrant.
*ResourceGrantsAPI* | [**resourceGrantsIdPatch**](docs/ResourceGrantsAPI.md#resourcegrantsidpatch) | **PATCH** /resourceGrants/{id} | Update single resourceGrant.
*ResourceGrantsAPI* | [**resourceGrantsIdRelationshipsGranteeGet**](docs/ResourceGrantsAPI.md#resourcegrantsidrelationshipsgranteeget) | **GET** /resourceGrants/{id}/relationships/grantee | Get grantee relationship (\&quot;to-one\&quot;).
*ResourceGrantsAPI* | [**resourceGrantsIdRelationshipsInvitationGet**](docs/ResourceGrantsAPI.md#resourcegrantsidrelationshipsinvitationget) | **GET** /resourceGrants/{id}/relationships/invitation | Get invitation relationship (\&quot;to-one\&quot;).
*ResourceGrantsAPI* | [**resourceGrantsIdRelationshipsSubjectGet**](docs/ResourceGrantsAPI.md#resourcegrantsidrelationshipssubjectget) | **GET** /resourceGrants/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*ResourceGrantsAPI* | [**resourceGrantsPost**](docs/ResourceGrantsAPI.md#resourcegrantspost) | **POST** /resourceGrants | Create single resourceGrant.
*SavedSharesAPI* | [**savedSharesPost**](docs/SavedSharesAPI.md#savedsharespost) | **POST** /savedShares | Create single savedShare.
*ScopesAPI* | [**scopesGet**](docs/ScopesAPI.md#scopesget) | **GET** /scopes | Get multiple scopes.
*SearchHistoryEntriesAPI* | [**searchHistoryEntriesIdDelete**](docs/SearchHistoryEntriesAPI.md#searchhistoryentriesiddelete) | **DELETE** /searchHistoryEntries/{id} | Delete single searchHistoryEntrie.
*SearchResultsAPI* | [**searchResultsGet**](docs/SearchResultsAPI.md#searchresultsget) | **GET** /searchResults | Get search results by query.
*SearchResultsAPI* | [**searchResultsIdRelationshipsAlbumsGet**](docs/SearchResultsAPI.md#searchresultsidrelationshipsalbumsget) | **GET** /searchResults/{id}/relationships/albums | Get albums relationship (\&quot;to-many\&quot;).
*SearchResultsAPI* | [**searchResultsIdRelationshipsArtistsGet**](docs/SearchResultsAPI.md#searchresultsidrelationshipsartistsget) | **GET** /searchResults/{id}/relationships/artists | Get artists relationship (\&quot;to-many\&quot;).
*SearchResultsAPI* | [**searchResultsIdRelationshipsPlaylistsGet**](docs/SearchResultsAPI.md#searchresultsidrelationshipsplaylistsget) | **GET** /searchResults/{id}/relationships/playlists | Get playlists relationship (\&quot;to-many\&quot;).
*SearchResultsAPI* | [**searchResultsIdRelationshipsTopHitsGet**](docs/SearchResultsAPI.md#searchresultsidrelationshipstophitsget) | **GET** /searchResults/{id}/relationships/topHits | Get topHits relationship (\&quot;to-many\&quot;).
*SearchResultsAPI* | [**searchResultsIdRelationshipsTracksGet**](docs/SearchResultsAPI.md#searchresultsidrelationshipstracksget) | **GET** /searchResults/{id}/relationships/tracks | Get tracks relationship (\&quot;to-many\&quot;).
*SearchResultsAPI* | [**searchResultsIdRelationshipsVideosGet**](docs/SearchResultsAPI.md#searchresultsidrelationshipsvideosget) | **GET** /searchResults/{id}/relationships/videos | Get videos relationship (\&quot;to-many\&quot;).
*SearchSuggestionsAPI* | [**searchSuggestionsGet**](docs/SearchSuggestionsAPI.md#searchsuggestionsget) | **GET** /searchSuggestions | Get search suggestions by query.
*SearchSuggestionsAPI* | [**searchSuggestionsIdRelationshipsDirectHitsGet**](docs/SearchSuggestionsAPI.md#searchsuggestionsidrelationshipsdirecthitsget) | **GET** /searchSuggestions/{id}/relationships/directHits | Get directHits relationship (\&quot;to-many\&quot;).
*SearchSuggestionsAPI* | [**searchSuggestionsIdRelationshipsHistoryGet**](docs/SearchSuggestionsAPI.md#searchsuggestionsidrelationshipshistoryget) | **GET** /searchSuggestions/{id}/relationships/history | Get history relationship (\&quot;to-many\&quot;).
*SharesAPI* | [**sharesGet**](docs/SharesAPI.md#sharesget) | **GET** /shares | Get multiple shares.
*SharesAPI* | [**sharesIdDelete**](docs/SharesAPI.md#sharesiddelete) | **DELETE** /shares/{id} | Delete single share.
*SharesAPI* | [**sharesIdGet**](docs/SharesAPI.md#sharesidget) | **GET** /shares/{id} | Get single share.
*SharesAPI* | [**sharesIdPatch**](docs/SharesAPI.md#sharesidpatch) | **PATCH** /shares/{id} | Update single share.
*SharesAPI* | [**sharesIdRelationshipsOwnersGet**](docs/SharesAPI.md#sharesidrelationshipsownersget) | **GET** /shares/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*SharesAPI* | [**sharesIdRelationshipsSharedResourcesGet**](docs/SharesAPI.md#sharesidrelationshipssharedresourcesget) | **GET** /shares/{id}/relationships/sharedResources | Get sharedResources relationship (\&quot;to-many\&quot;).
*SharesAPI* | [**sharesPost**](docs/SharesAPI.md#sharespost) | **POST** /shares | Create single share.
*SharingSummariesAPI* | [**sharingSummariesGet**](docs/SharingSummariesAPI.md#sharingsummariesget) | **GET** /sharingSummaries | Get multiple sharingSummaries.
*SharingSummariesAPI* | [**sharingSummariesIdRelationshipsSubjectGet**](docs/SharingSummariesAPI.md#sharingsummariesidrelationshipssubjectget) | **GET** /sharingSummaries/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*SquareConnectionsAPI* | [**squareConnectionsIdGet**](docs/SquareConnectionsAPI.md#squareconnectionsidget) | **GET** /squareConnections/{id} | Get single squareConnection.
*SquareConnectionsAPI* | [**squareConnectionsIdRelationshipsSelectedSiteGet**](docs/SquareConnectionsAPI.md#squareconnectionsidrelationshipsselectedsiteget) | **GET** /squareConnections/{id}/relationships/selectedSite | Get selectedSite relationship (\&quot;to-one\&quot;).
*SquareConnectionsAPI* | [**squareConnectionsIdRelationshipsSelectedSitePatch**](docs/SquareConnectionsAPI.md#squareconnectionsidrelationshipsselectedsitepatch) | **PATCH** /squareConnections/{id}/relationships/selectedSite | Update selectedSite relationship (\&quot;to-one\&quot;).
*SquareConnectionsAPI* | [**squareConnectionsIdRelationshipsSitesGet**](docs/SquareConnectionsAPI.md#squareconnectionsidrelationshipssitesget) | **GET** /squareConnections/{id}/relationships/sites | Get sites relationship (\&quot;to-many\&quot;).
*SquareConnectionsAPI* | [**squareConnectionsPost**](docs/SquareConnectionsAPI.md#squareconnectionspost) | **POST** /squareConnections | Create single squareConnection.
*SquareItemVariationPhysicalCountsAPI* | [**squareItemVariationPhysicalCountsPost**](docs/SquareItemVariationPhysicalCountsAPI.md#squareitemvariationphysicalcountspost) | **POST** /squareItemVariationPhysicalCounts | Create single squareItemVariationPhysicalCount.
*SquareItemVariationsAPI* | [**operationsPost**](docs/SquareItemVariationsAPI.md#operationspost) | **POST** /operations | Commit atomic resource operations
*SquareItemVariationsAPI* | [**squareItemVariationsIdDelete**](docs/SquareItemVariationsAPI.md#squareitemvariationsiddelete) | **DELETE** /squareItemVariations/{id} | Delete single squareItemVariation.
*SquareItemVariationsAPI* | [**squareItemVariationsIdGet**](docs/SquareItemVariationsAPI.md#squareitemvariationsidget) | **GET** /squareItemVariations/{id} | Get single squareItemVariation.
*SquareItemVariationsAPI* | [**squareItemVariationsIdPatch**](docs/SquareItemVariationsAPI.md#squareitemvariationsidpatch) | **PATCH** /squareItemVariations/{id} | Update single squareItemVariation.
*SquareItemVariationsAPI* | [**squareItemVariationsIdRelationshipsArtworksGet**](docs/SquareItemVariationsAPI.md#squareitemvariationsidrelationshipsartworksget) | **GET** /squareItemVariations/{id}/relationships/artworks | Get artworks relationship (\&quot;to-many\&quot;).
*SquareItemVariationsAPI* | [**squareItemVariationsIdRelationshipsArtworksPatch**](docs/SquareItemVariationsAPI.md#squareitemvariationsidrelationshipsartworkspatch) | **PATCH** /squareItemVariations/{id}/relationships/artworks | Update artworks relationship (\&quot;to-many\&quot;).
*SquareItemVariationsAPI* | [**squareItemVariationsIdRelationshipsOwnersGet**](docs/SquareItemVariationsAPI.md#squareitemvariationsidrelationshipsownersget) | **GET** /squareItemVariations/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*SquareItemVariationsAPI* | [**squareItemVariationsPost**](docs/SquareItemVariationsAPI.md#squareitemvariationspost) | **POST** /squareItemVariations | Create single squareItemVariation.
*SquareItemsAPI* | [**operationsPost**](docs/SquareItemsAPI.md#operationspost) | **POST** /operations | Commit atomic resource operations
*SquareItemsAPI* | [**squareItemsGet**](docs/SquareItemsAPI.md#squareitemsget) | **GET** /squareItems | Get multiple squareItems.
*SquareItemsAPI* | [**squareItemsIdDelete**](docs/SquareItemsAPI.md#squareitemsiddelete) | **DELETE** /squareItems/{id} | Delete single squareItem.
*SquareItemsAPI* | [**squareItemsIdGet**](docs/SquareItemsAPI.md#squareitemsidget) | **GET** /squareItems/{id} | Get single squareItem.
*SquareItemsAPI* | [**squareItemsIdPatch**](docs/SquareItemsAPI.md#squareitemsidpatch) | **PATCH** /squareItems/{id} | Update single squareItem.
*SquareItemsAPI* | [**squareItemsIdRelationshipsArtworksGet**](docs/SquareItemsAPI.md#squareitemsidrelationshipsartworksget) | **GET** /squareItems/{id}/relationships/artworks | Get artworks relationship (\&quot;to-many\&quot;).
*SquareItemsAPI* | [**squareItemsIdRelationshipsArtworksPatch**](docs/SquareItemsAPI.md#squareitemsidrelationshipsartworkspatch) | **PATCH** /squareItems/{id}/relationships/artworks | Update artworks relationship (\&quot;to-many\&quot;).
*SquareItemsAPI* | [**squareItemsIdRelationshipsOwnersGet**](docs/SquareItemsAPI.md#squareitemsidrelationshipsownersget) | **GET** /squareItems/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*SquareItemsAPI* | [**squareItemsIdRelationshipsVariationsGet**](docs/SquareItemsAPI.md#squareitemsidrelationshipsvariationsget) | **GET** /squareItems/{id}/relationships/variations | Get variations relationship (\&quot;to-many\&quot;).
*SquareItemsAPI* | [**squareItemsIdRelationshipsVariationsPatch**](docs/SquareItemsAPI.md#squareitemsidrelationshipsvariationspatch) | **PATCH** /squareItems/{id}/relationships/variations | Update variations relationship (\&quot;to-many\&quot;).
*SquareSitesAPI* | [**squareSitesIdRelationshipsItemsDelete**](docs/SquareSitesAPI.md#squaresitesidrelationshipsitemsdelete) | **DELETE** /squareSites/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*SquareSitesAPI* | [**squareSitesIdRelationshipsItemsGet**](docs/SquareSitesAPI.md#squaresitesidrelationshipsitemsget) | **GET** /squareSites/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*SquareSitesAPI* | [**squareSitesIdRelationshipsItemsPost**](docs/SquareSitesAPI.md#squaresitesidrelationshipsitemspost) | **POST** /squareSites/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*StripeConnectionsAPI* | [**stripeConnectionsGet**](docs/StripeConnectionsAPI.md#stripeconnectionsget) | **GET** /stripeConnections | Get multiple stripeConnections.
*StripeConnectionsAPI* | [**stripeConnectionsIdRelationshipsOwnersGet**](docs/StripeConnectionsAPI.md#stripeconnectionsidrelationshipsownersget) | **GET** /stripeConnections/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*StripeConnectionsAPI* | [**stripeConnectionsPost**](docs/StripeConnectionsAPI.md#stripeconnectionspost) | **POST** /stripeConnections | Create single stripeConnection.
*StripeDashboardLinksAPI* | [**stripeDashboardLinksGet**](docs/StripeDashboardLinksAPI.md#stripedashboardlinksget) | **GET** /stripeDashboardLinks | Get multiple stripeDashboardLinks.
*StripeDashboardLinksAPI* | [**stripeDashboardLinksIdRelationshipsOwnersGet**](docs/StripeDashboardLinksAPI.md#stripedashboardlinksidrelationshipsownersget) | **GET** /stripeDashboardLinks/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*StudioHomeEventTilesAPI* | [**studioHomeEventTilesIdGet**](docs/StudioHomeEventTilesAPI.md#studiohomeeventtilesidget) | **GET** /studioHomeEventTiles/{id} | Get single studioHomeEventTile.
*StudioHomeInsightTilesAPI* | [**studioHomeInsightTilesIdGet**](docs/StudioHomeInsightTilesAPI.md#studiohomeinsighttilesidget) | **GET** /studioHomeInsightTiles/{id} | Get single studioHomeInsightTile.
*StudioHomeInsightTilesAPI* | [**studioHomeInsightTilesIdRelationshipsItemsGet**](docs/StudioHomeInsightTilesAPI.md#studiohomeinsighttilesidrelationshipsitemsget) | **GET** /studioHomeInsightTiles/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*StudioHomeMerchTilesAPI* | [**studioHomeMerchTilesIdGet**](docs/StudioHomeMerchTilesAPI.md#studiohomemerchtilesidget) | **GET** /studioHomeMerchTiles/{id} | Get single studioHomeMerchTile.
*StudioHomeMerchTilesAPI* | [**studioHomeMerchTilesIdRelationshipsItemsGet**](docs/StudioHomeMerchTilesAPI.md#studiohomemerchtilesidrelationshipsitemsget) | **GET** /studioHomeMerchTiles/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*StudioHomeMerchTilesAPI* | [**studioHomeMerchTilesIdRelationshipsSquareConnectionGet**](docs/StudioHomeMerchTilesAPI.md#studiohomemerchtilesidrelationshipssquareconnectionget) | **GET** /studioHomeMerchTiles/{id}/relationships/squareConnection | Get squareConnection relationship (\&quot;to-one\&quot;).
*StudioHomeMusicTilesAPI* | [**studioHomeMusicTilesIdGet**](docs/StudioHomeMusicTilesAPI.md#studiohomemusictilesidget) | **GET** /studioHomeMusicTiles/{id} | Get single studioHomeMusicTile.
*StudioHomeMusicTilesAPI* | [**studioHomeMusicTilesIdRelationshipsItemsGet**](docs/StudioHomeMusicTilesAPI.md#studiohomemusictilesidrelationshipsitemsget) | **GET** /studioHomeMusicTiles/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*SubscriptionPriceChangeDecisionsAPI* | [**subscriptionPriceChangeDecisionsGet**](docs/SubscriptionPriceChangeDecisionsAPI.md#subscriptionpricechangedecisionsget) | **GET** /subscriptionPriceChangeDecisions | Get multiple subscriptionPriceChangeDecisions.
*SubscriptionPriceChangeDecisionsAPI* | [**subscriptionPriceChangeDecisionsIdPatch**](docs/SubscriptionPriceChangeDecisionsAPI.md#subscriptionpricechangedecisionsidpatch) | **PATCH** /subscriptionPriceChangeDecisions/{id} | Update single subscriptionPriceChangeDecision.
*SubscriptionPriceChangeDecisionsAPI* | [**subscriptionPriceChangeDecisionsIdRelationshipsPriceChangeGet**](docs/SubscriptionPriceChangeDecisionsAPI.md#subscriptionpricechangedecisionsidrelationshipspricechangeget) | **GET** /subscriptionPriceChangeDecisions/{id}/relationships/priceChange | Get priceChange relationship (\&quot;to-one\&quot;).
*SubscriptionPriceChangeDecisionsAPI* | [**subscriptionPriceChangeDecisionsPost**](docs/SubscriptionPriceChangeDecisionsAPI.md#subscriptionpricechangedecisionspost) | **POST** /subscriptionPriceChangeDecisions | Create single subscriptionPriceChangeDecision.
*TemporaryUserTokensAPI* | [**temporaryUserTokensIdGet**](docs/TemporaryUserTokensAPI.md#temporaryusertokensidget) | **GET** /temporaryUserTokens/{id} | Get single temporaryUserToken.
*TemporaryUserTokensAPI* | [**temporaryUserTokensIdRelationshipsOwnersGet**](docs/TemporaryUserTokensAPI.md#temporaryusertokensidrelationshipsownersget) | **GET** /temporaryUserTokens/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*TemporaryUserTokensAPI* | [**temporaryUserTokensPost**](docs/TemporaryUserTokensAPI.md#temporaryusertokenspost) | **POST** /temporaryUserTokens | Create single temporaryUserToken.
*TermsAPI* | [**termsGet**](docs/TermsAPI.md#termsget) | **GET** /terms | Get multiple terms.
*TermsAPI* | [**termsIdGet**](docs/TermsAPI.md#termsidget) | **GET** /terms/{id} | Get single term.
*TrackFilesAPI* | [**trackFilesIdGet**](docs/TrackFilesAPI.md#trackfilesidget) | **GET** /trackFiles/{id} | Get single trackFile.
*TrackManifestsAPI* | [**trackManifestsIdGet**](docs/TrackManifestsAPI.md#trackmanifestsidget) | **GET** /trackManifests/{id} | Get single trackManifest.
*TrackSourceFilesAPI* | [**trackSourceFilesIdGet**](docs/TrackSourceFilesAPI.md#tracksourcefilesidget) | **GET** /trackSourceFiles/{id} | Get single trackSourceFile.
*TrackSourceFilesAPI* | [**trackSourceFilesIdRelationshipsCommentSummaryGet**](docs/TrackSourceFilesAPI.md#tracksourcefilesidrelationshipscommentsummaryget) | **GET** /trackSourceFiles/{id}/relationships/commentSummary | Get commentSummary relationship (\&quot;to-one\&quot;).
*TrackSourceFilesAPI* | [**trackSourceFilesIdRelationshipsOwnersGet**](docs/TrackSourceFilesAPI.md#tracksourcefilesidrelationshipsownersget) | **GET** /trackSourceFiles/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*TrackSourceFilesAPI* | [**trackSourceFilesIdRelationshipsReactionSummaryGet**](docs/TrackSourceFilesAPI.md#tracksourcefilesidrelationshipsreactionsummaryget) | **GET** /trackSourceFiles/{id}/relationships/reactionSummary | Get reactionSummary relationship (\&quot;to-one\&quot;).
*TrackSourceFilesAPI* | [**trackSourceFilesIdRelationshipsTrackGet**](docs/TrackSourceFilesAPI.md#tracksourcefilesidrelationshipstrackget) | **GET** /trackSourceFiles/{id}/relationships/track | Get track relationship (\&quot;to-one\&quot;).
*TrackSourceFilesAPI* | [**trackSourceFilesPost**](docs/TrackSourceFilesAPI.md#tracksourcefilespost) | **POST** /trackSourceFiles | Create single trackSourceFile.
*TrackStatisticsAPI* | [**trackStatisticsIdGet**](docs/TrackStatisticsAPI.md#trackstatisticsidget) | **GET** /trackStatistics/{id} | Get single trackStatistic.
*TrackStatisticsAPI* | [**trackStatisticsIdRelationshipsOwnersGet**](docs/TrackStatisticsAPI.md#trackstatisticsidrelationshipsownersget) | **GET** /trackStatistics/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksGet**](docs/TracksAPI.md#tracksget) | **GET** /tracks | Get multiple tracks.
*TracksAPI* | [**tracksIdDelete**](docs/TracksAPI.md#tracksiddelete) | **DELETE** /tracks/{id} | Delete single track.
*TracksAPI* | [**tracksIdGet**](docs/TracksAPI.md#tracksidget) | **GET** /tracks/{id} | Get single track.
*TracksAPI* | [**tracksIdPatch**](docs/TracksAPI.md#tracksidpatch) | **PATCH** /tracks/{id} | Update single track.
*TracksAPI* | [**tracksIdRelationshipsAlbumsGet**](docs/TracksAPI.md#tracksidrelationshipsalbumsget) | **GET** /tracks/{id}/relationships/albums | Get albums relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsAlbumsPatch**](docs/TracksAPI.md#tracksidrelationshipsalbumspatch) | **PATCH** /tracks/{id}/relationships/albums | Update albums relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsArtistsGet**](docs/TracksAPI.md#tracksidrelationshipsartistsget) | **GET** /tracks/{id}/relationships/artists | Get artists relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsArtistsPatch**](docs/TracksAPI.md#tracksidrelationshipsartistspatch) | **PATCH** /tracks/{id}/relationships/artists | Update artists relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsCreditsGet**](docs/TracksAPI.md#tracksidrelationshipscreditsget) | **GET** /tracks/{id}/relationships/credits | Get credits relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsDownloadGet**](docs/TracksAPI.md#tracksidrelationshipsdownloadget) | **GET** /tracks/{id}/relationships/download | Get download relationship (\&quot;to-one\&quot;).
*TracksAPI* | [**tracksIdRelationshipsGenresGet**](docs/TracksAPI.md#tracksidrelationshipsgenresget) | **GET** /tracks/{id}/relationships/genres | Get genres relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsLyricsGet**](docs/TracksAPI.md#tracksidrelationshipslyricsget) | **GET** /tracks/{id}/relationships/lyrics | Get lyrics relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsMetadataStatusGet**](docs/TracksAPI.md#tracksidrelationshipsmetadatastatusget) | **GET** /tracks/{id}/relationships/metadataStatus | Get metadataStatus relationship (\&quot;to-one\&quot;).
*TracksAPI* | [**tracksIdRelationshipsOwnersGet**](docs/TracksAPI.md#tracksidrelationshipsownersget) | **GET** /tracks/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsPriceConfigGet**](docs/TracksAPI.md#tracksidrelationshipspriceconfigget) | **GET** /tracks/{id}/relationships/priceConfig | Get priceConfig relationship (\&quot;to-one\&quot;).
*TracksAPI* | [**tracksIdRelationshipsProvidersGet**](docs/TracksAPI.md#tracksidrelationshipsprovidersget) | **GET** /tracks/{id}/relationships/providers | Get providers relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsRadioGet**](docs/TracksAPI.md#tracksidrelationshipsradioget) | **GET** /tracks/{id}/relationships/radio | Get radio relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsReplacementGet**](docs/TracksAPI.md#tracksidrelationshipsreplacementget) | **GET** /tracks/{id}/relationships/replacement | Get replacement relationship (\&quot;to-one\&quot;).
*TracksAPI* | [**tracksIdRelationshipsSharesGet**](docs/TracksAPI.md#tracksidrelationshipssharesget) | **GET** /tracks/{id}/relationships/shares | Get shares relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsSimilarTracksGet**](docs/TracksAPI.md#tracksidrelationshipssimilartracksget) | **GET** /tracks/{id}/relationships/similarTracks | Get similarTracks relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsSourceFileGet**](docs/TracksAPI.md#tracksidrelationshipssourcefileget) | **GET** /tracks/{id}/relationships/sourceFile | Get sourceFile relationship (\&quot;to-one\&quot;).
*TracksAPI* | [**tracksIdRelationshipsSuggestedTracksGet**](docs/TracksAPI.md#tracksidrelationshipssuggestedtracksget) | **GET** /tracks/{id}/relationships/suggestedTracks | Get suggestedTracks relationship (\&quot;to-many\&quot;).
*TracksAPI* | [**tracksIdRelationshipsTrackStatisticsGet**](docs/TracksAPI.md#tracksidrelationshipstrackstatisticsget) | **GET** /tracks/{id}/relationships/trackStatistics | Get trackStatistics relationship (\&quot;to-one\&quot;).
*TracksAPI* | [**tracksIdRelationshipsUsageRulesGet**](docs/TracksAPI.md#tracksidrelationshipsusagerulesget) | **GET** /tracks/{id}/relationships/usageRules | Get usageRules relationship (\&quot;to-one\&quot;).
*TracksAPI* | [**tracksPost**](docs/TracksAPI.md#trackspost) | **POST** /tracks | Create single track.
*TracksMetadataStatusAPI* | [**tracksMetadataStatusIdGet**](docs/TracksMetadataStatusAPI.md#tracksmetadatastatusidget) | **GET** /tracksMetadataStatus/{id} | Get single tracksMetadataStatu.
*UsageRulesAPI* | [**usageRulesIdGet**](docs/UsageRulesAPI.md#usagerulesidget) | **GET** /usageRules/{id} | Get single usageRule.
*UsageRulesAPI* | [**usageRulesPost**](docs/UsageRulesAPI.md#usagerulespost) | **POST** /usageRules | Create single usageRule.
*UserCollectionAlbumsAPI* | [**userCollectionAlbumsIdGet**](docs/UserCollectionAlbumsAPI.md#usercollectionalbumsidget) | **GET** /userCollectionAlbums/{id} | Get single userCollectionAlbum.
*UserCollectionAlbumsAPI* | [**userCollectionAlbumsIdRelationshipsItemsDelete**](docs/UserCollectionAlbumsAPI.md#usercollectionalbumsidrelationshipsitemsdelete) | **DELETE** /userCollectionAlbums/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*UserCollectionAlbumsAPI* | [**userCollectionAlbumsIdRelationshipsItemsGet**](docs/UserCollectionAlbumsAPI.md#usercollectionalbumsidrelationshipsitemsget) | **GET** /userCollectionAlbums/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserCollectionAlbumsAPI* | [**userCollectionAlbumsIdRelationshipsItemsPost**](docs/UserCollectionAlbumsAPI.md#usercollectionalbumsidrelationshipsitemspost) | **POST** /userCollectionAlbums/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*UserCollectionAlbumsAPI* | [**userCollectionAlbumsIdRelationshipsOwnersGet**](docs/UserCollectionAlbumsAPI.md#usercollectionalbumsidrelationshipsownersget) | **GET** /userCollectionAlbums/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserCollectionArtistsAPI* | [**userCollectionArtistsIdGet**](docs/UserCollectionArtistsAPI.md#usercollectionartistsidget) | **GET** /userCollectionArtists/{id} | Get single userCollectionArtist.
*UserCollectionArtistsAPI* | [**userCollectionArtistsIdRelationshipsItemsDelete**](docs/UserCollectionArtistsAPI.md#usercollectionartistsidrelationshipsitemsdelete) | **DELETE** /userCollectionArtists/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*UserCollectionArtistsAPI* | [**userCollectionArtistsIdRelationshipsItemsGet**](docs/UserCollectionArtistsAPI.md#usercollectionartistsidrelationshipsitemsget) | **GET** /userCollectionArtists/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserCollectionArtistsAPI* | [**userCollectionArtistsIdRelationshipsItemsPost**](docs/UserCollectionArtistsAPI.md#usercollectionartistsidrelationshipsitemspost) | **POST** /userCollectionArtists/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*UserCollectionArtistsAPI* | [**userCollectionArtistsIdRelationshipsOwnersGet**](docs/UserCollectionArtistsAPI.md#usercollectionartistsidrelationshipsownersget) | **GET** /userCollectionArtists/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserCollectionFoldersAPI* | [**userCollectionFoldersGet**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersget) | **GET** /userCollectionFolders | Get multiple userCollectionFolders.
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdDelete**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersiddelete) | **DELETE** /userCollectionFolders/{id} | Delete single userCollectionFolder.
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdGet**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersidget) | **GET** /userCollectionFolders/{id} | Get single userCollectionFolder.
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdPatch**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersidpatch) | **PATCH** /userCollectionFolders/{id} | Update single userCollectionFolder.
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdRelationshipsItemsDelete**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersidrelationshipsitemsdelete) | **DELETE** /userCollectionFolders/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdRelationshipsItemsGet**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersidrelationshipsitemsget) | **GET** /userCollectionFolders/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdRelationshipsItemsPost**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersidrelationshipsitemspost) | **POST** /userCollectionFolders/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdRelationshipsOwnersGet**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersidrelationshipsownersget) | **GET** /userCollectionFolders/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserCollectionFoldersAPI* | [**userCollectionFoldersIdRelationshipsUserCollectionGet**](docs/UserCollectionFoldersAPI.md#usercollectionfoldersidrelationshipsusercollectionget) | **GET** /userCollectionFolders/{id}/relationships/userCollection | Get userCollection relationship (\&quot;to-one\&quot;).
*UserCollectionFoldersAPI* | [**userCollectionFoldersPost**](docs/UserCollectionFoldersAPI.md#usercollectionfolderspost) | **POST** /userCollectionFolders | Create single userCollectionFolder.
*UserCollectionPlaylistsAPI* | [**userCollectionPlaylistsIdGet**](docs/UserCollectionPlaylistsAPI.md#usercollectionplaylistsidget) | **GET** /userCollectionPlaylists/{id} | Get single userCollectionPlaylist.
*UserCollectionPlaylistsAPI* | [**userCollectionPlaylistsIdRelationshipsItemsDelete**](docs/UserCollectionPlaylistsAPI.md#usercollectionplaylistsidrelationshipsitemsdelete) | **DELETE** /userCollectionPlaylists/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*UserCollectionPlaylistsAPI* | [**userCollectionPlaylistsIdRelationshipsItemsGet**](docs/UserCollectionPlaylistsAPI.md#usercollectionplaylistsidrelationshipsitemsget) | **GET** /userCollectionPlaylists/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserCollectionPlaylistsAPI* | [**userCollectionPlaylistsIdRelationshipsItemsPost**](docs/UserCollectionPlaylistsAPI.md#usercollectionplaylistsidrelationshipsitemspost) | **POST** /userCollectionPlaylists/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*UserCollectionPlaylistsAPI* | [**userCollectionPlaylistsIdRelationshipsOwnersGet**](docs/UserCollectionPlaylistsAPI.md#usercollectionplaylistsidrelationshipsownersget) | **GET** /userCollectionPlaylists/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserCollectionSaveForLatersAPI* | [**userCollectionSaveForLatersIdGet**](docs/UserCollectionSaveForLatersAPI.md#usercollectionsaveforlatersidget) | **GET** /userCollectionSaveForLaters/{id} | Get single userCollectionSaveForLater.
*UserCollectionSaveForLatersAPI* | [**userCollectionSaveForLatersIdRelationshipsItemsDelete**](docs/UserCollectionSaveForLatersAPI.md#usercollectionsaveforlatersidrelationshipsitemsdelete) | **DELETE** /userCollectionSaveForLaters/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*UserCollectionSaveForLatersAPI* | [**userCollectionSaveForLatersIdRelationshipsItemsGet**](docs/UserCollectionSaveForLatersAPI.md#usercollectionsaveforlatersidrelationshipsitemsget) | **GET** /userCollectionSaveForLaters/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserCollectionSaveForLatersAPI* | [**userCollectionSaveForLatersIdRelationshipsItemsPost**](docs/UserCollectionSaveForLatersAPI.md#usercollectionsaveforlatersidrelationshipsitemspost) | **POST** /userCollectionSaveForLaters/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*UserCollectionSaveForLatersAPI* | [**userCollectionSaveForLatersIdRelationshipsOwnersGet**](docs/UserCollectionSaveForLatersAPI.md#usercollectionsaveforlatersidrelationshipsownersget) | **GET** /userCollectionSaveForLaters/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserCollectionTracksAPI* | [**userCollectionTracksIdGet**](docs/UserCollectionTracksAPI.md#usercollectiontracksidget) | **GET** /userCollectionTracks/{id} | Get single userCollectionTrack.
*UserCollectionTracksAPI* | [**userCollectionTracksIdRelationshipsItemsDelete**](docs/UserCollectionTracksAPI.md#usercollectiontracksidrelationshipsitemsdelete) | **DELETE** /userCollectionTracks/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*UserCollectionTracksAPI* | [**userCollectionTracksIdRelationshipsItemsGet**](docs/UserCollectionTracksAPI.md#usercollectiontracksidrelationshipsitemsget) | **GET** /userCollectionTracks/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserCollectionTracksAPI* | [**userCollectionTracksIdRelationshipsItemsPost**](docs/UserCollectionTracksAPI.md#usercollectiontracksidrelationshipsitemspost) | **POST** /userCollectionTracks/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*UserCollectionTracksAPI* | [**userCollectionTracksIdRelationshipsOwnersGet**](docs/UserCollectionTracksAPI.md#usercollectiontracksidrelationshipsownersget) | **GET** /userCollectionTracks/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserCollectionVideosAPI* | [**userCollectionVideosIdGet**](docs/UserCollectionVideosAPI.md#usercollectionvideosidget) | **GET** /userCollectionVideos/{id} | Get single userCollectionVideo.
*UserCollectionVideosAPI* | [**userCollectionVideosIdRelationshipsItemsDelete**](docs/UserCollectionVideosAPI.md#usercollectionvideosidrelationshipsitemsdelete) | **DELETE** /userCollectionVideos/{id}/relationships/items | Delete from items relationship (\&quot;to-many\&quot;).
*UserCollectionVideosAPI* | [**userCollectionVideosIdRelationshipsItemsGet**](docs/UserCollectionVideosAPI.md#usercollectionvideosidrelationshipsitemsget) | **GET** /userCollectionVideos/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserCollectionVideosAPI* | [**userCollectionVideosIdRelationshipsItemsPost**](docs/UserCollectionVideosAPI.md#usercollectionvideosidrelationshipsitemspost) | **POST** /userCollectionVideos/{id}/relationships/items | Add to items relationship (\&quot;to-many\&quot;).
*UserCollectionVideosAPI* | [**userCollectionVideosIdRelationshipsOwnersGet**](docs/UserCollectionVideosAPI.md#usercollectionvideosidrelationshipsownersget) | **GET** /userCollectionVideos/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserDailyMixesAPI* | [**userDailyMixesIdGet**](docs/UserDailyMixesAPI.md#userdailymixesidget) | **GET** /userDailyMixes/{id} | Get single userDailyMixe.
*UserDailyMixesAPI* | [**userDailyMixesIdRelationshipsItemsGet**](docs/UserDailyMixesAPI.md#userdailymixesidrelationshipsitemsget) | **GET** /userDailyMixes/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserDataExportRequestsAPI* | [**userDataExportRequestsPost**](docs/UserDataExportRequestsAPI.md#userdataexportrequestspost) | **POST** /userDataExportRequests | Create single userDataExportRequest.
*UserDataExportsAPI* | [**userDataExportsGet**](docs/UserDataExportsAPI.md#userdataexportsget) | **GET** /userDataExports | Get multiple userDataExports.
*UserDataExportsAPI* | [**userDataExportsIdGet**](docs/UserDataExportsAPI.md#userdataexportsidget) | **GET** /userDataExports/{id} | Get single userDataExport.
*UserDataExportsAPI* | [**userDataExportsIdRelationshipsOwnersGet**](docs/UserDataExportsAPI.md#userdataexportsidrelationshipsownersget) | **GET** /userDataExports/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserDataExportsAPI* | [**userDataExportsPost**](docs/UserDataExportsAPI.md#userdataexportspost) | **POST** /userDataExports | Create single userDataExport.
*UserDiscoveryMixesAPI* | [**userDiscoveryMixesIdGet**](docs/UserDiscoveryMixesAPI.md#userdiscoverymixesidget) | **GET** /userDiscoveryMixes/{id} | Get single userDiscoveryMixe.
*UserDiscoveryMixesAPI* | [**userDiscoveryMixesIdRelationshipsItemsGet**](docs/UserDiscoveryMixesAPI.md#userdiscoverymixesidrelationshipsitemsget) | **GET** /userDiscoveryMixes/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserFeedItemsAPI* | [**userFeedItemsGet**](docs/UserFeedItemsAPI.md#userfeeditemsget) | **GET** /userFeedItems | Get multiple userFeedItems.
*UserFeedItemsAPI* | [**userFeedItemsIdRelationshipsActorsGet**](docs/UserFeedItemsAPI.md#userfeeditemsidrelationshipsactorsget) | **GET** /userFeedItems/{id}/relationships/actors | Get actors relationship (\&quot;to-many\&quot;).
*UserFeedItemsAPI* | [**userFeedItemsIdRelationshipsCommentGet**](docs/UserFeedItemsAPI.md#userfeeditemsidrelationshipscommentget) | **GET** /userFeedItems/{id}/relationships/comment | Get comment relationship (\&quot;to-one\&quot;).
*UserFeedItemsAPI* | [**userFeedItemsIdRelationshipsSubjectGet**](docs/UserFeedItemsAPI.md#userfeeditemsidrelationshipssubjectget) | **GET** /userFeedItems/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*UserFeedsAPI* | [**userFeedsIdGet**](docs/UserFeedsAPI.md#userfeedsidget) | **GET** /userFeeds/{id} | Get single userFeed.
*UserFeedsAPI* | [**userFeedsIdPatch**](docs/UserFeedsAPI.md#userfeedsidpatch) | **PATCH** /userFeeds/{id} | Update single userFeed.
*UserNewReleaseMixesAPI* | [**userNewReleaseMixesIdGet**](docs/UserNewReleaseMixesAPI.md#usernewreleasemixesidget) | **GET** /userNewReleaseMixes/{id} | Get single userNewReleaseMixe.
*UserNewReleaseMixesAPI* | [**userNewReleaseMixesIdRelationshipsItemsGet**](docs/UserNewReleaseMixesAPI.md#usernewreleasemixesidrelationshipsitemsget) | **GET** /userNewReleaseMixes/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserOfflineMixesAPI* | [**userOfflineMixesIdGet**](docs/UserOfflineMixesAPI.md#userofflinemixesidget) | **GET** /userOfflineMixes/{id} | Get single userOfflineMixe.
*UserOfflineMixesAPI* | [**userOfflineMixesIdRelationshipsItemsGet**](docs/UserOfflineMixesAPI.md#userofflinemixesidrelationshipsitemsget) | **GET** /userOfflineMixes/{id}/relationships/items | Get items relationship (\&quot;to-many\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdGet**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidget) | **GET** /userPlaybackStates/{id} | Get single userPlaybackState.
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdPatch**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidpatch) | **PATCH** /userPlaybackStates/{id} | Update single userPlaybackState.
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsActivePlayerGet**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipsactiveplayerget) | **GET** /userPlaybackStates/{id}/relationships/activePlayer | Get activePlayer relationship (\&quot;to-one\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsActivePlayerPatch**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipsactiveplayerpatch) | **PATCH** /userPlaybackStates/{id}/relationships/activePlayer | Update activePlayer relationship (\&quot;to-one\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsAvailablePlayersDelete**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipsavailableplayersdelete) | **DELETE** /userPlaybackStates/{id}/relationships/availablePlayers | Delete from availablePlayers relationship (\&quot;to-many\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsAvailablePlayersGet**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipsavailableplayersget) | **GET** /userPlaybackStates/{id}/relationships/availablePlayers | Get availablePlayers relationship (\&quot;to-many\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsAvailablePlayersPost**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipsavailableplayerspost) | **POST** /userPlaybackStates/{id}/relationships/availablePlayers | Add to availablePlayers relationship (\&quot;to-many\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsChangeEventStreamGet**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipschangeeventstreamget) | **GET** /userPlaybackStates/{id}/relationships/changeEventStream | Get changeEventStream relationship (\&quot;to-one\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsPlayQueueGet**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipsplayqueueget) | **GET** /userPlaybackStates/{id}/relationships/playQueue | Get playQueue relationship (\&quot;to-one\&quot;).
*UserPlaybackStatesAPI* | [**userPlaybackStatesIdRelationshipsPlayQueuePatch**](docs/UserPlaybackStatesAPI.md#userplaybackstatesidrelationshipsplayqueuepatch) | **PATCH** /userPlaybackStates/{id}/relationships/playQueue | Update playQueue relationship (\&quot;to-one\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdGet**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidget) | **GET** /userRecommendationBlocks/{id} | Get single userRecommendationBlock.
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsArtistsDelete**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipsartistsdelete) | **DELETE** /userRecommendationBlocks/{id}/relationships/artists | Delete from artists relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsArtistsGet**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipsartistsget) | **GET** /userRecommendationBlocks/{id}/relationships/artists | Get artists relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsArtistsPost**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipsartistspost) | **POST** /userRecommendationBlocks/{id}/relationships/artists | Add to artists relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsOwnersGet**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipsownersget) | **GET** /userRecommendationBlocks/{id}/relationships/owners | Get owners relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsTracksDelete**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipstracksdelete) | **DELETE** /userRecommendationBlocks/{id}/relationships/tracks | Delete from tracks relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsTracksGet**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipstracksget) | **GET** /userRecommendationBlocks/{id}/relationships/tracks | Get tracks relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsTracksPost**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipstrackspost) | **POST** /userRecommendationBlocks/{id}/relationships/tracks | Add to tracks relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsVideosDelete**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipsvideosdelete) | **DELETE** /userRecommendationBlocks/{id}/relationships/videos | Delete from videos relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsVideosGet**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipsvideosget) | **GET** /userRecommendationBlocks/{id}/relationships/videos | Get videos relationship (\&quot;to-many\&quot;).
*UserRecommendationBlocksAPI* | [**userRecommendationBlocksIdRelationshipsVideosPost**](docs/UserRecommendationBlocksAPI.md#userrecommendationblocksidrelationshipsvideospost) | **POST** /userRecommendationBlocks/{id}/relationships/videos | Add to videos relationship (\&quot;to-many\&quot;).
*UserReportsAPI* | [**userReportsPost**](docs/UserReportsAPI.md#userreportspost) | **POST** /userReports | Create single userReport.
*UserSubscriptionPriceChangesAPI* | [**userSubscriptionPriceChangesGet**](docs/UserSubscriptionPriceChangesAPI.md#usersubscriptionpricechangesget) | **GET** /userSubscriptionPriceChanges | Get multiple userSubscriptionPriceChanges.
*UserSubscriptionPriceChangesAPI* | [**userSubscriptionPriceChangesIdRelationshipsDecisionGet**](docs/UserSubscriptionPriceChangesAPI.md#usersubscriptionpricechangesidrelationshipsdecisionget) | **GET** /userSubscriptionPriceChanges/{id}/relationships/decision | Get decision relationship (\&quot;to-one\&quot;).
*UsersAPI* | [**usersIdGet**](docs/UsersAPI.md#usersidget) | **GET** /users/{id} | Get single user.
*UsersAPI* | [**usersIdRelationshipsArtistGet**](docs/UsersAPI.md#usersidrelationshipsartistget) | **GET** /users/{id}/relationships/artist | Get artist relationship (\&quot;to-one\&quot;).
*VideoManifestsAPI* | [**videoManifestsIdGet**](docs/VideoManifestsAPI.md#videomanifestsidget) | **GET** /videoManifests/{id} | Get single videoManifest.
*VideosAPI* | [**videosGet**](docs/VideosAPI.md#videosget) | **GET** /videos | Get multiple videos.
*VideosAPI* | [**videosIdGet**](docs/VideosAPI.md#videosidget) | **GET** /videos/{id} | Get single video.
*VideosAPI* | [**videosIdRelationshipsAlbumsGet**](docs/VideosAPI.md#videosidrelationshipsalbumsget) | **GET** /videos/{id}/relationships/albums | Get albums relationship (\&quot;to-many\&quot;).
*VideosAPI* | [**videosIdRelationshipsArtistsGet**](docs/VideosAPI.md#videosidrelationshipsartistsget) | **GET** /videos/{id}/relationships/artists | Get artists relationship (\&quot;to-many\&quot;).
*VideosAPI* | [**videosIdRelationshipsCreditsGet**](docs/VideosAPI.md#videosidrelationshipscreditsget) | **GET** /videos/{id}/relationships/credits | Get credits relationship (\&quot;to-many\&quot;).
*VideosAPI* | [**videosIdRelationshipsProvidersGet**](docs/VideosAPI.md#videosidrelationshipsprovidersget) | **GET** /videos/{id}/relationships/providers | Get providers relationship (\&quot;to-many\&quot;).
*VideosAPI* | [**videosIdRelationshipsReplacementGet**](docs/VideosAPI.md#videosidrelationshipsreplacementget) | **GET** /videos/{id}/relationships/replacement | Get replacement relationship (\&quot;to-one\&quot;).
*VideosAPI* | [**videosIdRelationshipsSimilarVideosGet**](docs/VideosAPI.md#videosidrelationshipssimilarvideosget) | **GET** /videos/{id}/relationships/similarVideos | Get similarVideos relationship (\&quot;to-many\&quot;).
*VideosAPI* | [**videosIdRelationshipsSuggestedVideosGet**](docs/VideosAPI.md#videosidrelationshipssuggestedvideosget) | **GET** /videos/{id}/relationships/suggestedVideos | Get suggestedVideos relationship (\&quot;to-many\&quot;).
*VideosAPI* | [**videosIdRelationshipsThumbnailArtGet**](docs/VideosAPI.md#videosidrelationshipsthumbnailartget) | **GET** /videos/{id}/relationships/thumbnailArt | Get thumbnailArt relationship (\&quot;to-many\&quot;).
*VideosAPI* | [**videosIdRelationshipsUsageRulesGet**](docs/VideosAPI.md#videosidrelationshipsusagerulesget) | **GET** /videos/{id}/relationships/usageRules | Get usageRules relationship (\&quot;to-one\&quot;).
*ViewerContextsAPI* | [**viewerContextsGet**](docs/ViewerContextsAPI.md#viewercontextsget) | **GET** /viewerContexts | Get multiple viewerContexts.
*ViewerContextsAPI* | [**viewerContextsIdGet**](docs/ViewerContextsAPI.md#viewercontextsidget) | **GET** /viewerContexts/{id} | Get single viewerContext.
*ViewerContextsAPI* | [**viewerContextsIdRelationshipsCommentsGet**](docs/ViewerContextsAPI.md#viewercontextsidrelationshipscommentsget) | **GET** /viewerContexts/{id}/relationships/comments | Get comments relationship (\&quot;to-many\&quot;).
*ViewerContextsAPI* | [**viewerContextsIdRelationshipsReactionsGet**](docs/ViewerContextsAPI.md#viewercontextsidrelationshipsreactionsget) | **GET** /viewerContexts/{id}/relationships/reactions | Get reactions relationship (\&quot;to-many\&quot;).
*ViewerContextsAPI* | [**viewerContextsIdRelationshipsSubjectGet**](docs/ViewerContextsAPI.md#viewercontextsidrelationshipssubjectget) | **GET** /viewerContexts/{id}/relationships/subject | Get subject relationship (\&quot;to-one\&quot;).
*ViewerContextsAPI* | [**viewerContextsIdRelationshipsViewerGet**](docs/ViewerContextsAPI.md#viewercontextsidrelationshipsviewerget) | **GET** /viewerContexts/{id}/relationships/viewer | Get viewer relationship (\&quot;to-one\&quot;).


## Documentation For Models

 - [AcceptedTermsAttributes](docs/AcceptedTermsAttributes.md)
 - [AcceptedTermsCreateOperationPayload](docs/AcceptedTermsCreateOperationPayload.md)
 - [AcceptedTermsCreateOperationPayloadData](docs/AcceptedTermsCreateOperationPayloadData.md)
 - [AcceptedTermsCreateOperationPayloadDataRelationships](docs/AcceptedTermsCreateOperationPayloadDataRelationships.md)
 - [AcceptedTermsCreateOperationPayloadDataRelationshipsTerms](docs/AcceptedTermsCreateOperationPayloadDataRelationshipsTerms.md)
 - [AcceptedTermsCreateOperationPayloadDataRelationshipsTermsData](docs/AcceptedTermsCreateOperationPayloadDataRelationshipsTermsData.md)
 - [AcceptedTermsCreateResource409ResponseBody](docs/AcceptedTermsCreateResource409ResponseBody.md)
 - [AcceptedTermsCreateResource409ResponseBodyErrorsInner](docs/AcceptedTermsCreateResource409ResponseBodyErrorsInner.md)
 - [AcceptedTermsCreateSingleResourceDataDocument](docs/AcceptedTermsCreateSingleResourceDataDocument.md)
 - [AcceptedTermsMultiResourceDataDocument](docs/AcceptedTermsMultiResourceDataDocument.md)
 - [AcceptedTermsOwnersMultiRelationshipDataDocument](docs/AcceptedTermsOwnersMultiRelationshipDataDocument.md)
 - [AcceptedTermsOwnersMultiRelationshipObject](docs/AcceptedTermsOwnersMultiRelationshipObject.md)
 - [AcceptedTermsRelationships](docs/AcceptedTermsRelationships.md)
 - [AcceptedTermsResourceObject](docs/AcceptedTermsResourceObject.md)
 - [AcceptedTermsTermsSingleRelationshipDataDocument](docs/AcceptedTermsTermsSingleRelationshipDataDocument.md)
 - [AcceptedTermsTermsSingleRelationshipObject](docs/AcceptedTermsTermsSingleRelationshipObject.md)
 - [AlbumStatisticsAttributes](docs/AlbumStatisticsAttributes.md)
 - [AlbumStatisticsOwnersMultiRelationshipDataDocument](docs/AlbumStatisticsOwnersMultiRelationshipDataDocument.md)
 - [AlbumStatisticsOwnersMultiRelationshipObject](docs/AlbumStatisticsOwnersMultiRelationshipObject.md)
 - [AlbumStatisticsRelationships](docs/AlbumStatisticsRelationships.md)
 - [AlbumStatisticsResourceObject](docs/AlbumStatisticsResourceObject.md)
 - [AlbumStatisticsSingleResourceDataDocument](docs/AlbumStatisticsSingleResourceDataDocument.md)
 - [AlbumsAlbumStatisticsSingleRelationshipDataDocument](docs/AlbumsAlbumStatisticsSingleRelationshipDataDocument.md)
 - [AlbumsAlbumStatisticsSingleRelationshipObject](docs/AlbumsAlbumStatisticsSingleRelationshipObject.md)
 - [AlbumsArtistsMultiRelationshipDataDocument](docs/AlbumsArtistsMultiRelationshipDataDocument.md)
 - [AlbumsArtistsMultiRelationshipObject](docs/AlbumsArtistsMultiRelationshipObject.md)
 - [AlbumsArtistsRelationshipUpdateOperationPayload](docs/AlbumsArtistsRelationshipUpdateOperationPayload.md)
 - [AlbumsArtistsRelationshipUpdateOperationPayloadData](docs/AlbumsArtistsRelationshipUpdateOperationPayloadData.md)
 - [AlbumsArtistsRelationshipUpdateOperationPayloadMeta](docs/AlbumsArtistsRelationshipUpdateOperationPayloadMeta.md)
 - [AlbumsArtistsUpdateMultiDataRelationship400ResponseBody](docs/AlbumsArtistsUpdateMultiDataRelationship400ResponseBody.md)
 - [AlbumsArtistsUpdateMultiDataRelationship400ResponseBodyErrorsInner](docs/AlbumsArtistsUpdateMultiDataRelationship400ResponseBodyErrorsInner.md)
 - [AlbumsArtistsUpdateMultiDataRelationship403ResponseBody](docs/AlbumsArtistsUpdateMultiDataRelationship403ResponseBody.md)
 - [AlbumsArtistsUpdateMultiDataRelationship403ResponseBodyErrorsInner](docs/AlbumsArtistsUpdateMultiDataRelationship403ResponseBodyErrorsInner.md)
 - [AlbumsAttributes](docs/AlbumsAttributes.md)
 - [AlbumsCoverArtMultiRelationshipDataDocument](docs/AlbumsCoverArtMultiRelationshipDataDocument.md)
 - [AlbumsCoverArtMultiRelationshipObject](docs/AlbumsCoverArtMultiRelationshipObject.md)
 - [AlbumsCoverArtRelationshipUpdateOperationPayload](docs/AlbumsCoverArtRelationshipUpdateOperationPayload.md)
 - [AlbumsCoverArtRelationshipUpdateOperationPayloadData](docs/AlbumsCoverArtRelationshipUpdateOperationPayloadData.md)
 - [AlbumsCoverArtUpdateMultiDataRelationship400ResponseBody](docs/AlbumsCoverArtUpdateMultiDataRelationship400ResponseBody.md)
 - [AlbumsCoverArtUpdateMultiDataRelationship403ResponseBody](docs/AlbumsCoverArtUpdateMultiDataRelationship403ResponseBody.md)
 - [AlbumsCreateOperationPayload](docs/AlbumsCreateOperationPayload.md)
 - [AlbumsCreateOperationPayloadData](docs/AlbumsCreateOperationPayloadData.md)
 - [AlbumsCreateOperationPayloadDataAttributes](docs/AlbumsCreateOperationPayloadDataAttributes.md)
 - [AlbumsCreateOperationPayloadDataRelationships](docs/AlbumsCreateOperationPayloadDataRelationships.md)
 - [AlbumsCreateOperationPayloadDataRelationshipsArtists](docs/AlbumsCreateOperationPayloadDataRelationshipsArtists.md)
 - [AlbumsCreateOperationPayloadDataRelationshipsArtistsData](docs/AlbumsCreateOperationPayloadDataRelationshipsArtistsData.md)
 - [AlbumsCreateOperationPayloadDataRelationshipsGenres](docs/AlbumsCreateOperationPayloadDataRelationshipsGenres.md)
 - [AlbumsCreateOperationPayloadDataRelationshipsGenresData](docs/AlbumsCreateOperationPayloadDataRelationshipsGenresData.md)
 - [AlbumsCreateOperationPayloadDataRelationshipsLocation](docs/AlbumsCreateOperationPayloadDataRelationshipsLocation.md)
 - [AlbumsCreateOperationPayloadDataRelationshipsLocationData](docs/AlbumsCreateOperationPayloadDataRelationshipsLocationData.md)
 - [AlbumsCreateResource400ResponseBody](docs/AlbumsCreateResource400ResponseBody.md)
 - [AlbumsCreateResource403ResponseBody](docs/AlbumsCreateResource403ResponseBody.md)
 - [AlbumsCreateSingleResourceDataDocument](docs/AlbumsCreateSingleResourceDataDocument.md)
 - [AlbumsDeleteResource400ResponseBody](docs/AlbumsDeleteResource400ResponseBody.md)
 - [AlbumsDeleteResource403ResponseBody](docs/AlbumsDeleteResource403ResponseBody.md)
 - [AlbumsGenresMultiRelationshipDataDocument](docs/AlbumsGenresMultiRelationshipDataDocument.md)
 - [AlbumsGenresMultiRelationshipObject](docs/AlbumsGenresMultiRelationshipObject.md)
 - [AlbumsItemsMultiRelationshipDataDocument](docs/AlbumsItemsMultiRelationshipDataDocument.md)
 - [AlbumsItemsMultiRelationshipObject](docs/AlbumsItemsMultiRelationshipObject.md)
 - [AlbumsItemsRelationshipUpdateOperationPayload](docs/AlbumsItemsRelationshipUpdateOperationPayload.md)
 - [AlbumsItemsRelationshipUpdateOperationPayloadData](docs/AlbumsItemsRelationshipUpdateOperationPayloadData.md)
 - [AlbumsItemsRelationshipUpdateOperationPayloadMeta](docs/AlbumsItemsRelationshipUpdateOperationPayloadMeta.md)
 - [AlbumsItemsResourceIdentifier](docs/AlbumsItemsResourceIdentifier.md)
 - [AlbumsItemsResourceIdentifierMeta](docs/AlbumsItemsResourceIdentifierMeta.md)
 - [AlbumsItemsUpdateMultiDataRelationship400ResponseBody](docs/AlbumsItemsUpdateMultiDataRelationship400ResponseBody.md)
 - [AlbumsItemsUpdateMultiDataRelationship403ResponseBody](docs/AlbumsItemsUpdateMultiDataRelationship403ResponseBody.md)
 - [AlbumsLocationSingleRelationshipDataDocument](docs/AlbumsLocationSingleRelationshipDataDocument.md)
 - [AlbumsLocationSingleRelationshipObject](docs/AlbumsLocationSingleRelationshipObject.md)
 - [AlbumsMultiResourceDataDocument](docs/AlbumsMultiResourceDataDocument.md)
 - [AlbumsOwnersMultiRelationshipDataDocument](docs/AlbumsOwnersMultiRelationshipDataDocument.md)
 - [AlbumsOwnersMultiRelationshipObject](docs/AlbumsOwnersMultiRelationshipObject.md)
 - [AlbumsPriceConfigSingleRelationshipDataDocument](docs/AlbumsPriceConfigSingleRelationshipDataDocument.md)
 - [AlbumsPriceConfigSingleRelationshipObject](docs/AlbumsPriceConfigSingleRelationshipObject.md)
 - [AlbumsProvidersMultiRelationshipDataDocument](docs/AlbumsProvidersMultiRelationshipDataDocument.md)
 - [AlbumsProvidersMultiRelationshipObject](docs/AlbumsProvidersMultiRelationshipObject.md)
 - [AlbumsRelationships](docs/AlbumsRelationships.md)
 - [AlbumsReplacementResourceIdentifier](docs/AlbumsReplacementResourceIdentifier.md)
 - [AlbumsReplacementResourceIdentifierMeta](docs/AlbumsReplacementResourceIdentifierMeta.md)
 - [AlbumsReplacementSingleRelationshipDataDocument](docs/AlbumsReplacementSingleRelationshipDataDocument.md)
 - [AlbumsReplacementSingleRelationshipObject](docs/AlbumsReplacementSingleRelationshipObject.md)
 - [AlbumsResourceObject](docs/AlbumsResourceObject.md)
 - [AlbumsSharesMultiRelationshipDataDocument](docs/AlbumsSharesMultiRelationshipDataDocument.md)
 - [AlbumsSharesMultiRelationshipObject](docs/AlbumsSharesMultiRelationshipObject.md)
 - [AlbumsSimilarAlbumsMultiRelationshipDataDocument](docs/AlbumsSimilarAlbumsMultiRelationshipDataDocument.md)
 - [AlbumsSimilarAlbumsMultiRelationshipObject](docs/AlbumsSimilarAlbumsMultiRelationshipObject.md)
 - [AlbumsSimilarAlbumsResourceIdentifier](docs/AlbumsSimilarAlbumsResourceIdentifier.md)
 - [AlbumsSimilarAlbumsResourceIdentifierMeta](docs/AlbumsSimilarAlbumsResourceIdentifierMeta.md)
 - [AlbumsSingleResourceDataDocument](docs/AlbumsSingleResourceDataDocument.md)
 - [AlbumsSuggestedCoverArtsMultiRelationshipDataDocument](docs/AlbumsSuggestedCoverArtsMultiRelationshipDataDocument.md)
 - [AlbumsSuggestedCoverArtsMultiRelationshipDataDocumentMeta](docs/AlbumsSuggestedCoverArtsMultiRelationshipDataDocumentMeta.md)
 - [AlbumsSuggestedCoverArtsMultiRelationshipObject](docs/AlbumsSuggestedCoverArtsMultiRelationshipObject.md)
 - [AlbumsSuggestedCoverArtsResourceIdentifier](docs/AlbumsSuggestedCoverArtsResourceIdentifier.md)
 - [AlbumsSuggestedCoverArtsResourceIdentifierMeta](docs/AlbumsSuggestedCoverArtsResourceIdentifierMeta.md)
 - [AlbumsUpdateOperationPayload](docs/AlbumsUpdateOperationPayload.md)
 - [AlbumsUpdateOperationPayloadData](docs/AlbumsUpdateOperationPayloadData.md)
 - [AlbumsUpdateOperationPayloadDataAttributes](docs/AlbumsUpdateOperationPayloadDataAttributes.md)
 - [AlbumsUpdateOperationPayloadDataRelationships](docs/AlbumsUpdateOperationPayloadDataRelationships.md)
 - [AlbumsUpdateOperationPayloadDataRelationshipsGenres](docs/AlbumsUpdateOperationPayloadDataRelationshipsGenres.md)
 - [AlbumsUpdateOperationPayloadDataRelationshipsGenresData](docs/AlbumsUpdateOperationPayloadDataRelationshipsGenresData.md)
 - [AlbumsUpdateResource400ResponseBody](docs/AlbumsUpdateResource400ResponseBody.md)
 - [AlbumsUpdateResource400ResponseBodyErrorsInner](docs/AlbumsUpdateResource400ResponseBodyErrorsInner.md)
 - [AlbumsUpdateResource403ResponseBody](docs/AlbumsUpdateResource403ResponseBody.md)
 - [AlbumsUpdateResource403ResponseBodyErrorsInner](docs/AlbumsUpdateResource403ResponseBodyErrorsInner.md)
 - [AlbumsUpdateResource503ResponseBody](docs/AlbumsUpdateResource503ResponseBody.md)
 - [AlbumsUpdateResource503ResponseBodyErrorsInner](docs/AlbumsUpdateResource503ResponseBodyErrorsInner.md)
 - [AlbumsUsageRulesSingleRelationshipDataDocument](docs/AlbumsUsageRulesSingleRelationshipDataDocument.md)
 - [AlbumsUsageRulesSingleRelationshipObject](docs/AlbumsUsageRulesSingleRelationshipObject.md)
 - [AppreciationsAttributes](docs/AppreciationsAttributes.md)
 - [AppreciationsCreateOperationPayload](docs/AppreciationsCreateOperationPayload.md)
 - [AppreciationsCreateOperationPayloadData](docs/AppreciationsCreateOperationPayloadData.md)
 - [AppreciationsCreateOperationPayloadDataRelationships](docs/AppreciationsCreateOperationPayloadDataRelationships.md)
 - [AppreciationsCreateOperationPayloadDataRelationshipsAppreciatedItem](docs/AppreciationsCreateOperationPayloadDataRelationshipsAppreciatedItem.md)
 - [AppreciationsCreateOperationPayloadDataRelationshipsAppreciatedItemData](docs/AppreciationsCreateOperationPayloadDataRelationshipsAppreciatedItemData.md)
 - [AppreciationsCreateOperationPayloadMeta](docs/AppreciationsCreateOperationPayloadMeta.md)
 - [AppreciationsCreateSingleResourceDataDocument](docs/AppreciationsCreateSingleResourceDataDocument.md)
 - [AppreciationsResourceObject](docs/AppreciationsResourceObject.md)
 - [ArtistBiographiesAttributes](docs/ArtistBiographiesAttributes.md)
 - [ArtistBiographiesOwnersMultiRelationshipDataDocument](docs/ArtistBiographiesOwnersMultiRelationshipDataDocument.md)
 - [ArtistBiographiesOwnersMultiRelationshipObject](docs/ArtistBiographiesOwnersMultiRelationshipObject.md)
 - [ArtistBiographiesRelationships](docs/ArtistBiographiesRelationships.md)
 - [ArtistBiographiesResourceObject](docs/ArtistBiographiesResourceObject.md)
 - [ArtistBiographiesSingleResourceDataDocument](docs/ArtistBiographiesSingleResourceDataDocument.md)
 - [ArtistBiographiesUpdateOperationPayload](docs/ArtistBiographiesUpdateOperationPayload.md)
 - [ArtistBiographiesUpdateOperationPayloadData](docs/ArtistBiographiesUpdateOperationPayloadData.md)
 - [ArtistBiographiesUpdateOperationPayloadDataAttributes](docs/ArtistBiographiesUpdateOperationPayloadDataAttributes.md)
 - [ArtistClaimStatusesAttributes](docs/ArtistClaimStatusesAttributes.md)
 - [ArtistClaimStatusesMultiResourceDataDocument](docs/ArtistClaimStatusesMultiResourceDataDocument.md)
 - [ArtistClaimStatusesResourceObject](docs/ArtistClaimStatusesResourceObject.md)
 - [ArtistClaimsAcceptedArtistsMultiRelationshipDataDocument](docs/ArtistClaimsAcceptedArtistsMultiRelationshipDataDocument.md)
 - [ArtistClaimsAcceptedArtistsMultiRelationshipObject](docs/ArtistClaimsAcceptedArtistsMultiRelationshipObject.md)
 - [ArtistClaimsAcceptedArtistsRelationshipUpdateOperationPayload](docs/ArtistClaimsAcceptedArtistsRelationshipUpdateOperationPayload.md)
 - [ArtistClaimsAcceptedArtistsRelationshipUpdateOperationPayloadData](docs/ArtistClaimsAcceptedArtistsRelationshipUpdateOperationPayloadData.md)
 - [ArtistClaimsAttributes](docs/ArtistClaimsAttributes.md)
 - [ArtistClaimsCreateOperationPayload](docs/ArtistClaimsCreateOperationPayload.md)
 - [ArtistClaimsCreateOperationPayloadData](docs/ArtistClaimsCreateOperationPayloadData.md)
 - [ArtistClaimsCreateOperationPayloadDataAttributes](docs/ArtistClaimsCreateOperationPayloadDataAttributes.md)
 - [ArtistClaimsCreateOperationPayloadMeta](docs/ArtistClaimsCreateOperationPayloadMeta.md)
 - [ArtistClaimsCreateSingleResourceDataDocument](docs/ArtistClaimsCreateSingleResourceDataDocument.md)
 - [ArtistClaimsMultiResourceDataDocument](docs/ArtistClaimsMultiResourceDataDocument.md)
 - [ArtistClaimsOwnersMultiRelationshipDataDocument](docs/ArtistClaimsOwnersMultiRelationshipDataDocument.md)
 - [ArtistClaimsOwnersMultiRelationshipObject](docs/ArtistClaimsOwnersMultiRelationshipObject.md)
 - [ArtistClaimsRecommendedArtistsMultiRelationshipDataDocument](docs/ArtistClaimsRecommendedArtistsMultiRelationshipDataDocument.md)
 - [ArtistClaimsRecommendedArtistsMultiRelationshipObject](docs/ArtistClaimsRecommendedArtistsMultiRelationshipObject.md)
 - [ArtistClaimsRelationships](docs/ArtistClaimsRelationships.md)
 - [ArtistClaimsResourceObject](docs/ArtistClaimsResourceObject.md)
 - [ArtistClaimsSingleResourceDataDocument](docs/ArtistClaimsSingleResourceDataDocument.md)
 - [ArtistClaimsUpdateOperationPayload](docs/ArtistClaimsUpdateOperationPayload.md)
 - [ArtistClaimsUpdateOperationPayloadData](docs/ArtistClaimsUpdateOperationPayloadData.md)
 - [ArtistClaimsUpdateOperationPayloadMeta](docs/ArtistClaimsUpdateOperationPayloadMeta.md)
 - [ArtistRolesAttributes](docs/ArtistRolesAttributes.md)
 - [ArtistRolesResourceObject](docs/ArtistRolesResourceObject.md)
 - [ArtistRolesSingleResourceDataDocument](docs/ArtistRolesSingleResourceDataDocument.md)
 - [ArtistSalesStatisticsArtistSingleRelationshipDataDocument](docs/ArtistSalesStatisticsArtistSingleRelationshipDataDocument.md)
 - [ArtistSalesStatisticsArtistSingleRelationshipObject](docs/ArtistSalesStatisticsArtistSingleRelationshipObject.md)
 - [ArtistSalesStatisticsAttributes](docs/ArtistSalesStatisticsAttributes.md)
 - [ArtistSalesStatisticsBuyerSourceShare](docs/ArtistSalesStatisticsBuyerSourceShare.md)
 - [ArtistSalesStatisticsBuyerSources](docs/ArtistSalesStatisticsBuyerSources.md)
 - [ArtistSalesStatisticsByType](docs/ArtistSalesStatisticsByType.md)
 - [ArtistSalesStatisticsMultiResourceDataDocument](docs/ArtistSalesStatisticsMultiResourceDataDocument.md)
 - [ArtistSalesStatisticsNetSales](docs/ArtistSalesStatisticsNetSales.md)
 - [ArtistSalesStatisticsRefunds](docs/ArtistSalesStatisticsRefunds.md)
 - [ArtistSalesStatisticsRelationships](docs/ArtistSalesStatisticsRelationships.md)
 - [ArtistSalesStatisticsResourceObject](docs/ArtistSalesStatisticsResourceObject.md)
 - [ArtistSalesStatisticsSeries](docs/ArtistSalesStatisticsSeries.md)
 - [ArtistSalesStatisticsSeriesPoint](docs/ArtistSalesStatisticsSeriesPoint.md)
 - [ArtistSalesStatisticsTopSellersMultiRelationshipDataDocument](docs/ArtistSalesStatisticsTopSellersMultiRelationshipDataDocument.md)
 - [ArtistSalesStatisticsTopSellersMultiRelationshipDataDocumentMeta](docs/ArtistSalesStatisticsTopSellersMultiRelationshipDataDocumentMeta.md)
 - [ArtistSalesStatisticsTopSellersMultiRelationshipObject](docs/ArtistSalesStatisticsTopSellersMultiRelationshipObject.md)
 - [ArtistSalesStatisticsTopSellersResourceIdentifier](docs/ArtistSalesStatisticsTopSellersResourceIdentifier.md)
 - [ArtistSalesStatisticsTopSellersResourceIdentifierMeta](docs/ArtistSalesStatisticsTopSellersResourceIdentifierMeta.md)
 - [ArtistStatisticsBucketPeriod](docs/ArtistStatisticsBucketPeriod.md)
 - [ArtistStatisticsWindowPeriod](docs/ArtistStatisticsWindowPeriod.md)
 - [ArtistStreamsStatisticsArtistSingleRelationshipDataDocument](docs/ArtistStreamsStatisticsArtistSingleRelationshipDataDocument.md)
 - [ArtistStreamsStatisticsArtistSingleRelationshipObject](docs/ArtistStreamsStatisticsArtistSingleRelationshipObject.md)
 - [ArtistStreamsStatisticsAttributes](docs/ArtistStreamsStatisticsAttributes.md)
 - [ArtistStreamsStatisticsCount](docs/ArtistStreamsStatisticsCount.md)
 - [ArtistStreamsStatisticsCountryListeners](docs/ArtistStreamsStatisticsCountryListeners.md)
 - [ArtistStreamsStatisticsMultiResourceDataDocument](docs/ArtistStreamsStatisticsMultiResourceDataDocument.md)
 - [ArtistStreamsStatisticsOtherPlays](docs/ArtistStreamsStatisticsOtherPlays.md)
 - [ArtistStreamsStatisticsPlays](docs/ArtistStreamsStatisticsPlays.md)
 - [ArtistStreamsStatisticsPlaysBySource](docs/ArtistStreamsStatisticsPlaysBySource.md)
 - [ArtistStreamsStatisticsRelationships](docs/ArtistStreamsStatisticsRelationships.md)
 - [ArtistStreamsStatisticsResourceObject](docs/ArtistStreamsStatisticsResourceObject.md)
 - [ArtistStreamsStatisticsSeries](docs/ArtistStreamsStatisticsSeries.md)
 - [ArtistStreamsStatisticsSeriesPoint](docs/ArtistStreamsStatisticsSeriesPoint.md)
 - [ArtistStreamsStatisticsSourcePlays](docs/ArtistStreamsStatisticsSourcePlays.md)
 - [ArtistStreamsStatisticsTopCountries](docs/ArtistStreamsStatisticsTopCountries.md)
 - [ArtistStreamsStatisticsTopTracksMultiRelationshipDataDocument](docs/ArtistStreamsStatisticsTopTracksMultiRelationshipDataDocument.md)
 - [ArtistStreamsStatisticsTopTracksMultiRelationshipDataDocumentMeta](docs/ArtistStreamsStatisticsTopTracksMultiRelationshipDataDocumentMeta.md)
 - [ArtistStreamsStatisticsTopTracksMultiRelationshipObject](docs/ArtistStreamsStatisticsTopTracksMultiRelationshipObject.md)
 - [ArtistStreamsStatisticsTopTracksResourceIdentifier](docs/ArtistStreamsStatisticsTopTracksResourceIdentifier.md)
 - [ArtistStreamsStatisticsTopTracksResourceIdentifierMeta](docs/ArtistStreamsStatisticsTopTracksResourceIdentifierMeta.md)
 - [ArtistsAlbumsMultiRelationshipDataDocument](docs/ArtistsAlbumsMultiRelationshipDataDocument.md)
 - [ArtistsAlbumsMultiRelationshipObject](docs/ArtistsAlbumsMultiRelationshipObject.md)
 - [ArtistsAlbumsResourceIdentifier](docs/ArtistsAlbumsResourceIdentifier.md)
 - [ArtistsAlbumsResourceIdentifierMeta](docs/ArtistsAlbumsResourceIdentifierMeta.md)
 - [ArtistsAttributes](docs/ArtistsAttributes.md)
 - [ArtistsBannerArtMultiRelationshipDataDocument](docs/ArtistsBannerArtMultiRelationshipDataDocument.md)
 - [ArtistsBannerArtMultiRelationshipObject](docs/ArtistsBannerArtMultiRelationshipObject.md)
 - [ArtistsBannerArtRelationshipUpdateOperationPayload](docs/ArtistsBannerArtRelationshipUpdateOperationPayload.md)
 - [ArtistsBannerArtRelationshipUpdateOperationPayloadData](docs/ArtistsBannerArtRelationshipUpdateOperationPayloadData.md)
 - [ArtistsBiographySingleRelationshipDataDocument](docs/ArtistsBiographySingleRelationshipDataDocument.md)
 - [ArtistsBiographySingleRelationshipObject](docs/ArtistsBiographySingleRelationshipObject.md)
 - [ArtistsClaimStatusSingleRelationshipDataDocument](docs/ArtistsClaimStatusSingleRelationshipDataDocument.md)
 - [ArtistsClaimStatusSingleRelationshipObject](docs/ArtistsClaimStatusSingleRelationshipObject.md)
 - [ArtistsCreateOperationPayload](docs/ArtistsCreateOperationPayload.md)
 - [ArtistsCreateOperationPayloadData](docs/ArtistsCreateOperationPayloadData.md)
 - [ArtistsCreateOperationPayloadDataAttributes](docs/ArtistsCreateOperationPayloadDataAttributes.md)
 - [ArtistsCreateOperationPayloadMeta](docs/ArtistsCreateOperationPayloadMeta.md)
 - [ArtistsCreateResource409ResponseBody](docs/ArtistsCreateResource409ResponseBody.md)
 - [ArtistsCreateSingleResourceDataDocument](docs/ArtistsCreateSingleResourceDataDocument.md)
 - [ArtistsFollowersMultiRelationshipDataDocument](docs/ArtistsFollowersMultiRelationshipDataDocument.md)
 - [ArtistsFollowersMultiRelationshipObject](docs/ArtistsFollowersMultiRelationshipObject.md)
 - [ArtistsFollowersResourceIdentifier](docs/ArtistsFollowersResourceIdentifier.md)
 - [ArtistsFollowersResourceIdentifierMeta](docs/ArtistsFollowersResourceIdentifierMeta.md)
 - [ArtistsFollowersResourceMetaViewerContext](docs/ArtistsFollowersResourceMetaViewerContext.md)
 - [ArtistsFollowingMultiRelationshipDataDocument](docs/ArtistsFollowingMultiRelationshipDataDocument.md)
 - [ArtistsFollowingMultiRelationshipObject](docs/ArtistsFollowingMultiRelationshipObject.md)
 - [ArtistsFollowingRelationshipAddOperationPayload](docs/ArtistsFollowingRelationshipAddOperationPayload.md)
 - [ArtistsFollowingRelationshipAddOperationPayloadData](docs/ArtistsFollowingRelationshipAddOperationPayloadData.md)
 - [ArtistsFollowingRelationshipRemoveOperationPayload](docs/ArtistsFollowingRelationshipRemoveOperationPayload.md)
 - [ArtistsFollowingRelationshipRemoveOperationPayloadData](docs/ArtistsFollowingRelationshipRemoveOperationPayloadData.md)
 - [ArtistsFollowingResourceIdentifier](docs/ArtistsFollowingResourceIdentifier.md)
 - [ArtistsFollowingResourceIdentifierMeta](docs/ArtistsFollowingResourceIdentifierMeta.md)
 - [ArtistsLogoArtMultiRelationshipDataDocument](docs/ArtistsLogoArtMultiRelationshipDataDocument.md)
 - [ArtistsLogoArtMultiRelationshipObject](docs/ArtistsLogoArtMultiRelationshipObject.md)
 - [ArtistsLogoArtRelationshipUpdateOperationPayload](docs/ArtistsLogoArtRelationshipUpdateOperationPayload.md)
 - [ArtistsLogoArtRelationshipUpdateOperationPayloadData](docs/ArtistsLogoArtRelationshipUpdateOperationPayloadData.md)
 - [ArtistsMultiResourceDataDocument](docs/ArtistsMultiResourceDataDocument.md)
 - [ArtistsOwnersMultiRelationshipDataDocument](docs/ArtistsOwnersMultiRelationshipDataDocument.md)
 - [ArtistsOwnersMultiRelationshipObject](docs/ArtistsOwnersMultiRelationshipObject.md)
 - [ArtistsProfileArtMultiRelationshipDataDocument](docs/ArtistsProfileArtMultiRelationshipDataDocument.md)
 - [ArtistsProfileArtMultiRelationshipObject](docs/ArtistsProfileArtMultiRelationshipObject.md)
 - [ArtistsProfileArtRelationshipUpdateOperationPayload](docs/ArtistsProfileArtRelationshipUpdateOperationPayload.md)
 - [ArtistsProfileArtRelationshipUpdateOperationPayloadData](docs/ArtistsProfileArtRelationshipUpdateOperationPayloadData.md)
 - [ArtistsRadioMultiRelationshipDataDocument](docs/ArtistsRadioMultiRelationshipDataDocument.md)
 - [ArtistsRadioMultiRelationshipObject](docs/ArtistsRadioMultiRelationshipObject.md)
 - [ArtistsRelationships](docs/ArtistsRelationships.md)
 - [ArtistsResourceObject](docs/ArtistsResourceObject.md)
 - [ArtistsRolesMultiRelationshipDataDocument](docs/ArtistsRolesMultiRelationshipDataDocument.md)
 - [ArtistsRolesMultiRelationshipObject](docs/ArtistsRolesMultiRelationshipObject.md)
 - [ArtistsSimilarArtistsMultiRelationshipDataDocument](docs/ArtistsSimilarArtistsMultiRelationshipDataDocument.md)
 - [ArtistsSimilarArtistsMultiRelationshipObject](docs/ArtistsSimilarArtistsMultiRelationshipObject.md)
 - [ArtistsSingleResourceDataDocument](docs/ArtistsSingleResourceDataDocument.md)
 - [ArtistsTrackProvidersMultiRelationshipDataDocument](docs/ArtistsTrackProvidersMultiRelationshipDataDocument.md)
 - [ArtistsTrackProvidersMultiRelationshipObject](docs/ArtistsTrackProvidersMultiRelationshipObject.md)
 - [ArtistsTrackProvidersResourceIdentifier](docs/ArtistsTrackProvidersResourceIdentifier.md)
 - [ArtistsTrackProvidersResourceIdentifierMeta](docs/ArtistsTrackProvidersResourceIdentifierMeta.md)
 - [ArtistsTracksMultiRelationshipDataDocument](docs/ArtistsTracksMultiRelationshipDataDocument.md)
 - [ArtistsTracksMultiRelationshipObject](docs/ArtistsTracksMultiRelationshipObject.md)
 - [ArtistsTracksResourceIdentifier](docs/ArtistsTracksResourceIdentifier.md)
 - [ArtistsTracksResourceIdentifierMeta](docs/ArtistsTracksResourceIdentifierMeta.md)
 - [ArtistsUpdateOperationPayload](docs/ArtistsUpdateOperationPayload.md)
 - [ArtistsUpdateOperationPayloadData](docs/ArtistsUpdateOperationPayloadData.md)
 - [ArtistsUpdateOperationPayloadDataAttributes](docs/ArtistsUpdateOperationPayloadDataAttributes.md)
 - [ArtistsUpdateOperationPayloadMeta](docs/ArtistsUpdateOperationPayloadMeta.md)
 - [ArtistsUpdateResource400ResponseBody](docs/ArtistsUpdateResource400ResponseBody.md)
 - [ArtistsUpdateResource400ResponseBodyErrorsInner](docs/ArtistsUpdateResource400ResponseBodyErrorsInner.md)
 - [ArtistsUpdateResource409ResponseBody](docs/ArtistsUpdateResource409ResponseBody.md)
 - [ArtistsVideosMultiRelationshipDataDocument](docs/ArtistsVideosMultiRelationshipDataDocument.md)
 - [ArtistsVideosMultiRelationshipObject](docs/ArtistsVideosMultiRelationshipObject.md)
 - [ArtistsVideosResourceIdentifier](docs/ArtistsVideosResourceIdentifier.md)
 - [ArtistsVideosResourceIdentifierMeta](docs/ArtistsVideosResourceIdentifierMeta.md)
 - [Artwork](docs/Artwork.md)
 - [ArtworkFile](docs/ArtworkFile.md)
 - [ArtworkFileMeta](docs/ArtworkFileMeta.md)
 - [ArtworkLibrariesArtworksMultiRelationshipDataDocument](docs/ArtworkLibrariesArtworksMultiRelationshipDataDocument.md)
 - [ArtworkLibrariesArtworksMultiRelationshipObject](docs/ArtworkLibrariesArtworksMultiRelationshipObject.md)
 - [ArtworkLibrariesArtworksResourceIdentifier](docs/ArtworkLibrariesArtworksResourceIdentifier.md)
 - [ArtworkLibrariesArtworksResourceIdentifierMeta](docs/ArtworkLibrariesArtworksResourceIdentifierMeta.md)
 - [ArtworkLibrariesAttributes](docs/ArtworkLibrariesAttributes.md)
 - [ArtworkLibrariesMultiResourceDataDocument](docs/ArtworkLibrariesMultiResourceDataDocument.md)
 - [ArtworkLibrariesRandomArtworkResourceIdentifier](docs/ArtworkLibrariesRandomArtworkResourceIdentifier.md)
 - [ArtworkLibrariesRandomArtworkResourceIdentifierMeta](docs/ArtworkLibrariesRandomArtworkResourceIdentifierMeta.md)
 - [ArtworkLibrariesRandomArtworkSingleRelationshipDataDocument](docs/ArtworkLibrariesRandomArtworkSingleRelationshipDataDocument.md)
 - [ArtworkLibrariesRandomArtworkSingleRelationshipObject](docs/ArtworkLibrariesRandomArtworkSingleRelationshipObject.md)
 - [ArtworkLibrariesRelationships](docs/ArtworkLibrariesRelationships.md)
 - [ArtworkLibrariesResourceObject](docs/ArtworkLibrariesResourceObject.md)
 - [ArtworkLibrariesSingleResourceDataDocument](docs/ArtworkLibrariesSingleResourceDataDocument.md)
 - [ArtworkSourceFile](docs/ArtworkSourceFile.md)
 - [ArtworkVisualMetadata](docs/ArtworkVisualMetadata.md)
 - [ArtworksAttributes](docs/ArtworksAttributes.md)
 - [ArtworksCreateOperationPayload](docs/ArtworksCreateOperationPayload.md)
 - [ArtworksCreateOperationPayloadData](docs/ArtworksCreateOperationPayloadData.md)
 - [ArtworksCreateOperationPayloadDataAttributes](docs/ArtworksCreateOperationPayloadDataAttributes.md)
 - [ArtworksCreateOperationPayloadDataAttributesSourceFile](docs/ArtworksCreateOperationPayloadDataAttributesSourceFile.md)
 - [ArtworksCreateSingleResourceDataDocument](docs/ArtworksCreateSingleResourceDataDocument.md)
 - [ArtworksMultiResourceDataDocument](docs/ArtworksMultiResourceDataDocument.md)
 - [ArtworksOwnersMultiRelationshipDataDocument](docs/ArtworksOwnersMultiRelationshipDataDocument.md)
 - [ArtworksOwnersMultiRelationshipObject](docs/ArtworksOwnersMultiRelationshipObject.md)
 - [ArtworksRelationships](docs/ArtworksRelationships.md)
 - [ArtworksResourceObject](docs/ArtworksResourceObject.md)
 - [ArtworksSingleResourceDataDocument](docs/ArtworksSingleResourceDataDocument.md)
 - [AtomicOperations400ResponseBody](docs/AtomicOperations400ResponseBody.md)
 - [AtomicOperations400ResponseBodyErrorsInner](docs/AtomicOperations400ResponseBodyErrorsInner.md)
 - [AtomicOperations403ResponseBody](docs/AtomicOperations403ResponseBody.md)
 - [AtomicOperations403ResponseBodyErrorsInner](docs/AtomicOperations403ResponseBodyErrorsInner.md)
 - [AtomicOperations404ResponseBody](docs/AtomicOperations404ResponseBody.md)
 - [AtomicOperations404ResponseBodyErrorsInner](docs/AtomicOperations404ResponseBodyErrorsInner.md)
 - [AtomicOperations405ResponseBody](docs/AtomicOperations405ResponseBody.md)
 - [AtomicOperations405ResponseBodyErrorsInner](docs/AtomicOperations405ResponseBodyErrorsInner.md)
 - [AtomicOperations406ResponseBody](docs/AtomicOperations406ResponseBody.md)
 - [AtomicOperations406ResponseBodyErrorsInner](docs/AtomicOperations406ResponseBodyErrorsInner.md)
 - [AtomicOperations409ResponseBody](docs/AtomicOperations409ResponseBody.md)
 - [AtomicOperations409ResponseBodyErrorsInner](docs/AtomicOperations409ResponseBodyErrorsInner.md)
 - [AtomicOperations415ResponseBody](docs/AtomicOperations415ResponseBody.md)
 - [AtomicOperations415ResponseBodyErrorsInner](docs/AtomicOperations415ResponseBodyErrorsInner.md)
 - [AtomicOperations422ResponseBody](docs/AtomicOperations422ResponseBody.md)
 - [AtomicOperations422ResponseBodyErrorsInner](docs/AtomicOperations422ResponseBodyErrorsInner.md)
 - [AtomicOperations429ResponseBody](docs/AtomicOperations429ResponseBody.md)
 - [AtomicOperations429ResponseBodyErrorsInner](docs/AtomicOperations429ResponseBodyErrorsInner.md)
 - [AtomicOperations500ResponseBody](docs/AtomicOperations500ResponseBody.md)
 - [AtomicOperations500ResponseBodyErrorsInner](docs/AtomicOperations500ResponseBodyErrorsInner.md)
 - [AtomicOperations503ResponseBody](docs/AtomicOperations503ResponseBody.md)
 - [AtomicOperations503ResponseBodyErrorsInner](docs/AtomicOperations503ResponseBodyErrorsInner.md)
 - [AtomicOperationsRequest](docs/AtomicOperationsRequest.md)
 - [AtomicOperationsRequestAtomicOperationsInner](docs/AtomicOperationsRequestAtomicOperationsInner.md)
 - [AtomicOperationsRequestAtomicOperationsInnerOneOf](docs/AtomicOperationsRequestAtomicOperationsInnerOneOf.md)
 - [AtomicOperationsRequestAtomicOperationsInnerOneOf1](docs/AtomicOperationsRequestAtomicOperationsInnerOneOf1.md)
 - [AtomicOperationsResponse](docs/AtomicOperationsResponse.md)
 - [AtomicOperationsResponseAtomicResultsInner](docs/AtomicOperationsResponseAtomicResultsInner.md)
 - [AtomicOperationsResponseAtomicResultsInnerOneOf](docs/AtomicOperationsResponseAtomicResultsInnerOneOf.md)
 - [AtomicOperationsResponseAtomicResultsInnerOneOf1](docs/AtomicOperationsResponseAtomicResultsInnerOneOf1.md)
 - [Audio](docs/Audio.md)
 - [AudioNormalizationData](docs/AudioNormalizationData.md)
 - [CatalogSubscriptionProductsAttributes](docs/CatalogSubscriptionProductsAttributes.md)
 - [CatalogSubscriptionProductsMultiResourceDataDocument](docs/CatalogSubscriptionProductsMultiResourceDataDocument.md)
 - [CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipDataDocument](docs/CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipDataDocument.md)
 - [CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipObject](docs/CatalogSubscriptionProductsPriceConfigurationsMultiRelationshipObject.md)
 - [CatalogSubscriptionProductsPriceConfigurationsReadMultiDataRelationship400ResponseBody](docs/CatalogSubscriptionProductsPriceConfigurationsReadMultiDataRelationship400ResponseBody.md)
 - [CatalogSubscriptionProductsPriceConfigurationsReadMultiDataRelationship400ResponseBodyErrorsInner](docs/CatalogSubscriptionProductsPriceConfigurationsReadMultiDataRelationship400ResponseBodyErrorsInner.md)
 - [CatalogSubscriptionProductsReadByFilter400ResponseBody](docs/CatalogSubscriptionProductsReadByFilter400ResponseBody.md)
 - [CatalogSubscriptionProductsRelationships](docs/CatalogSubscriptionProductsRelationships.md)
 - [CatalogSubscriptionProductsResourceObject](docs/CatalogSubscriptionProductsResourceObject.md)
 - [ChangeEventStreamsAttributes](docs/ChangeEventStreamsAttributes.md)
 - [ChangeEventStreamsResourceObject](docs/ChangeEventStreamsResourceObject.md)
 - [ClientCertificatesAttributes](docs/ClientCertificatesAttributes.md)
 - [ClientCertificatesCreateOperationPayload](docs/ClientCertificatesCreateOperationPayload.md)
 - [ClientCertificatesCreateOperationPayloadData](docs/ClientCertificatesCreateOperationPayloadData.md)
 - [ClientCertificatesCreateOperationPayloadDataRelationships](docs/ClientCertificatesCreateOperationPayloadDataRelationships.md)
 - [ClientCertificatesCreateOperationPayloadDataRelationshipsClient](docs/ClientCertificatesCreateOperationPayloadDataRelationshipsClient.md)
 - [ClientCertificatesCreateOperationPayloadDataRelationshipsClientData](docs/ClientCertificatesCreateOperationPayloadDataRelationshipsClientData.md)
 - [ClientCertificatesCreateResource403ResponseBody](docs/ClientCertificatesCreateResource403ResponseBody.md)
 - [ClientCertificatesCreateResource409ResponseBody](docs/ClientCertificatesCreateResource409ResponseBody.md)
 - [ClientCertificatesCreateSingleResourceDataDocument](docs/ClientCertificatesCreateSingleResourceDataDocument.md)
 - [ClientCertificatesOwnersMultiRelationshipDataDocument](docs/ClientCertificatesOwnersMultiRelationshipDataDocument.md)
 - [ClientCertificatesOwnersMultiRelationshipObject](docs/ClientCertificatesOwnersMultiRelationshipObject.md)
 - [ClientCertificatesOwnersReadMultiDataRelationship403ResponseBody](docs/ClientCertificatesOwnersReadMultiDataRelationship403ResponseBody.md)
 - [ClientCertificatesReadById403ResponseBody](docs/ClientCertificatesReadById403ResponseBody.md)
 - [ClientCertificatesRelationships](docs/ClientCertificatesRelationships.md)
 - [ClientCertificatesResourceObject](docs/ClientCertificatesResourceObject.md)
 - [ClientCertificatesSingleResourceDataDocument](docs/ClientCertificatesSingleResourceDataDocument.md)
 - [ClientsAttributes](docs/ClientsAttributes.md)
 - [ClientsCertificatesMultiRelationshipDataDocument](docs/ClientsCertificatesMultiRelationshipDataDocument.md)
 - [ClientsCertificatesMultiRelationshipObject](docs/ClientsCertificatesMultiRelationshipObject.md)
 - [ClientsCreateOperationPayload](docs/ClientsCreateOperationPayload.md)
 - [ClientsCreateOperationPayloadData](docs/ClientsCreateOperationPayloadData.md)
 - [ClientsCreateOperationPayloadDataAttributes](docs/ClientsCreateOperationPayloadDataAttributes.md)
 - [ClientsCreateResource403ResponseBody](docs/ClientsCreateResource403ResponseBody.md)
 - [ClientsCreateResource403ResponseBodyErrorsInner](docs/ClientsCreateResource403ResponseBodyErrorsInner.md)
 - [ClientsCreateSingleResourceDataDocument](docs/ClientsCreateSingleResourceDataDocument.md)
 - [ClientsDeleteResource403ResponseBody](docs/ClientsDeleteResource403ResponseBody.md)
 - [ClientsMultiResourceDataDocument](docs/ClientsMultiResourceDataDocument.md)
 - [ClientsOwnersMultiRelationshipDataDocument](docs/ClientsOwnersMultiRelationshipDataDocument.md)
 - [ClientsOwnersMultiRelationshipObject](docs/ClientsOwnersMultiRelationshipObject.md)
 - [ClientsReadByFilter403ResponseBody](docs/ClientsReadByFilter403ResponseBody.md)
 - [ClientsReadById403ResponseBody](docs/ClientsReadById403ResponseBody.md)
 - [ClientsRelationships](docs/ClientsRelationships.md)
 - [ClientsResourceObject](docs/ClientsResourceObject.md)
 - [ClientsSingleResourceDataDocument](docs/ClientsSingleResourceDataDocument.md)
 - [ClientsUpdateOperationPayload](docs/ClientsUpdateOperationPayload.md)
 - [ClientsUpdateOperationPayloadData](docs/ClientsUpdateOperationPayloadData.md)
 - [ClientsUpdateOperationPayloadDataAttributes](docs/ClientsUpdateOperationPayloadDataAttributes.md)
 - [ClientsUpdateResource403ResponseBody](docs/ClientsUpdateResource403ResponseBody.md)
 - [ClientsUpdateSingleResourceDataDocument](docs/ClientsUpdateSingleResourceDataDocument.md)
 - [CollaborationInviteRedemptionsAttributes](docs/CollaborationInviteRedemptionsAttributes.md)
 - [CollaborationInviteRedemptionsCreateOperationPayload](docs/CollaborationInviteRedemptionsCreateOperationPayload.md)
 - [CollaborationInviteRedemptionsCreateOperationPayloadData](docs/CollaborationInviteRedemptionsCreateOperationPayloadData.md)
 - [CollaborationInviteRedemptionsCreateOperationPayloadDataRelationships](docs/CollaborationInviteRedemptionsCreateOperationPayloadDataRelationships.md)
 - [CollaborationInviteRedemptionsCreateOperationPayloadDataRelationshipsInvite](docs/CollaborationInviteRedemptionsCreateOperationPayloadDataRelationshipsInvite.md)
 - [CollaborationInviteRedemptionsCreateOperationPayloadDataRelationshipsInviteData](docs/CollaborationInviteRedemptionsCreateOperationPayloadDataRelationshipsInviteData.md)
 - [CollaborationInviteRedemptionsCreateResource503ResponseBody](docs/CollaborationInviteRedemptionsCreateResource503ResponseBody.md)
 - [CollaborationInviteRedemptionsCreateSingleResourceDataDocument](docs/CollaborationInviteRedemptionsCreateSingleResourceDataDocument.md)
 - [CollaborationInviteRedemptionsResourceObject](docs/CollaborationInviteRedemptionsResourceObject.md)
 - [CollaborationInvitesAttributes](docs/CollaborationInvitesAttributes.md)
 - [CollaborationInvitesCreateOperationPayload](docs/CollaborationInvitesCreateOperationPayload.md)
 - [CollaborationInvitesCreateOperationPayloadData](docs/CollaborationInvitesCreateOperationPayloadData.md)
 - [CollaborationInvitesCreateOperationPayloadDataRelationships](docs/CollaborationInvitesCreateOperationPayloadDataRelationships.md)
 - [CollaborationInvitesCreateOperationPayloadDataRelationshipsSubject](docs/CollaborationInvitesCreateOperationPayloadDataRelationshipsSubject.md)
 - [CollaborationInvitesCreateOperationPayloadDataRelationshipsSubjectData](docs/CollaborationInvitesCreateOperationPayloadDataRelationshipsSubjectData.md)
 - [CollaborationInvitesCreateResource400ResponseBody](docs/CollaborationInvitesCreateResource400ResponseBody.md)
 - [CollaborationInvitesCreateResource400ResponseBodyErrorsInner](docs/CollaborationInvitesCreateResource400ResponseBodyErrorsInner.md)
 - [CollaborationInvitesCreateResource403ResponseBody](docs/CollaborationInvitesCreateResource403ResponseBody.md)
 - [CollaborationInvitesCreateResource403ResponseBodyErrorsInner](docs/CollaborationInvitesCreateResource403ResponseBodyErrorsInner.md)
 - [CollaborationInvitesCreateResource503ResponseBody](docs/CollaborationInvitesCreateResource503ResponseBody.md)
 - [CollaborationInvitesCreateSingleResourceDataDocument](docs/CollaborationInvitesCreateSingleResourceDataDocument.md)
 - [CollaborationInvitesDeleteResource503ResponseBody](docs/CollaborationInvitesDeleteResource503ResponseBody.md)
 - [CollaborationInvitesMultiResourceDataDocument](docs/CollaborationInvitesMultiResourceDataDocument.md)
 - [CollaborationInvitesOwnersMultiRelationshipDataDocument](docs/CollaborationInvitesOwnersMultiRelationshipDataDocument.md)
 - [CollaborationInvitesOwnersMultiRelationshipObject](docs/CollaborationInvitesOwnersMultiRelationshipObject.md)
 - [CollaborationInvitesRelationships](docs/CollaborationInvitesRelationships.md)
 - [CollaborationInvitesResourceObject](docs/CollaborationInvitesResourceObject.md)
 - [CollaborationInvitesSingleResourceDataDocument](docs/CollaborationInvitesSingleResourceDataDocument.md)
 - [CollaborationInvitesSubjectSingleRelationshipDataDocument](docs/CollaborationInvitesSubjectSingleRelationshipDataDocument.md)
 - [CollaborationInvitesSubjectSingleRelationshipObject](docs/CollaborationInvitesSubjectSingleRelationshipObject.md)
 - [CommentSummariesAttributes](docs/CommentSummariesAttributes.md)
 - [CommentSummariesMultiResourceDataDocument](docs/CommentSummariesMultiResourceDataDocument.md)
 - [CommentSummariesRelationships](docs/CommentSummariesRelationships.md)
 - [CommentSummariesResourceObject](docs/CommentSummariesResourceObject.md)
 - [CommentSummariesSubjectSingleRelationshipDataDocument](docs/CommentSummariesSubjectSingleRelationshipDataDocument.md)
 - [CommentSummariesSubjectSingleRelationshipObject](docs/CommentSummariesSubjectSingleRelationshipObject.md)
 - [CommentsAttributes](docs/CommentsAttributes.md)
 - [CommentsAuthorSingleRelationshipDataDocument](docs/CommentsAuthorSingleRelationshipDataDocument.md)
 - [CommentsAuthorSingleRelationshipObject](docs/CommentsAuthorSingleRelationshipObject.md)
 - [CommentsCommentSummarySingleRelationshipDataDocument](docs/CommentsCommentSummarySingleRelationshipDataDocument.md)
 - [CommentsCommentSummarySingleRelationshipObject](docs/CommentsCommentSummarySingleRelationshipObject.md)
 - [CommentsCreateOperationPayload](docs/CommentsCreateOperationPayload.md)
 - [CommentsCreateOperationPayloadData](docs/CommentsCreateOperationPayloadData.md)
 - [CommentsCreateOperationPayloadDataAttributes](docs/CommentsCreateOperationPayloadDataAttributes.md)
 - [CommentsCreateOperationPayloadDataRelationships](docs/CommentsCreateOperationPayloadDataRelationships.md)
 - [CommentsCreateOperationPayloadDataRelationshipsSubject](docs/CommentsCreateOperationPayloadDataRelationshipsSubject.md)
 - [CommentsCreateOperationPayloadDataRelationshipsSubjectData](docs/CommentsCreateOperationPayloadDataRelationshipsSubjectData.md)
 - [CommentsCreateSingleResourceDataDocument](docs/CommentsCreateSingleResourceDataDocument.md)
 - [CommentsMultiResourceDataDocument](docs/CommentsMultiResourceDataDocument.md)
 - [CommentsOwnersMultiRelationshipDataDocument](docs/CommentsOwnersMultiRelationshipDataDocument.md)
 - [CommentsOwnersMultiRelationshipObject](docs/CommentsOwnersMultiRelationshipObject.md)
 - [CommentsReactionSummarySingleRelationshipDataDocument](docs/CommentsReactionSummarySingleRelationshipDataDocument.md)
 - [CommentsReactionSummarySingleRelationshipObject](docs/CommentsReactionSummarySingleRelationshipObject.md)
 - [CommentsRelationships](docs/CommentsRelationships.md)
 - [CommentsResourceObject](docs/CommentsResourceObject.md)
 - [CommentsRootSubjectSingleRelationshipDataDocument](docs/CommentsRootSubjectSingleRelationshipDataDocument.md)
 - [CommentsRootSubjectSingleRelationshipObject](docs/CommentsRootSubjectSingleRelationshipObject.md)
 - [CommentsSingleResourceDataDocument](docs/CommentsSingleResourceDataDocument.md)
 - [CommentsSubjectSingleRelationshipDataDocument](docs/CommentsSubjectSingleRelationshipDataDocument.md)
 - [CommentsSubjectSingleRelationshipObject](docs/CommentsSubjectSingleRelationshipObject.md)
 - [CommentsUpdateOperationPayload](docs/CommentsUpdateOperationPayload.md)
 - [CommentsUpdateOperationPayloadData](docs/CommentsUpdateOperationPayloadData.md)
 - [CommentsUpdateOperationPayloadDataAttributes](docs/CommentsUpdateOperationPayloadDataAttributes.md)
 - [ContentClaimsAttributes](docs/ContentClaimsAttributes.md)
 - [ContentClaimsClaimedResourceResourceIdentifier](docs/ContentClaimsClaimedResourceResourceIdentifier.md)
 - [ContentClaimsClaimedResourceResourceIdentifierMeta](docs/ContentClaimsClaimedResourceResourceIdentifierMeta.md)
 - [ContentClaimsClaimedResourceSingleRelationshipDataDocument](docs/ContentClaimsClaimedResourceSingleRelationshipDataDocument.md)
 - [ContentClaimsClaimedResourceSingleRelationshipObject](docs/ContentClaimsClaimedResourceSingleRelationshipObject.md)
 - [ContentClaimsClaimingArtistSingleRelationshipDataDocument](docs/ContentClaimsClaimingArtistSingleRelationshipDataDocument.md)
 - [ContentClaimsClaimingArtistSingleRelationshipObject](docs/ContentClaimsClaimingArtistSingleRelationshipObject.md)
 - [ContentClaimsCreateOperationPayload](docs/ContentClaimsCreateOperationPayload.md)
 - [ContentClaimsCreateOperationPayloadData](docs/ContentClaimsCreateOperationPayloadData.md)
 - [ContentClaimsCreateOperationPayloadDataAttributes](docs/ContentClaimsCreateOperationPayloadDataAttributes.md)
 - [ContentClaimsCreateOperationPayloadDataRelationships](docs/ContentClaimsCreateOperationPayloadDataRelationships.md)
 - [ContentClaimsCreateOperationPayloadDataRelationshipsClaimedResource](docs/ContentClaimsCreateOperationPayloadDataRelationshipsClaimedResource.md)
 - [ContentClaimsCreateOperationPayloadDataRelationshipsClaimedResourceData](docs/ContentClaimsCreateOperationPayloadDataRelationshipsClaimedResourceData.md)
 - [ContentClaimsCreateOperationPayloadDataRelationshipsClaimingArtist](docs/ContentClaimsCreateOperationPayloadDataRelationshipsClaimingArtist.md)
 - [ContentClaimsCreateOperationPayloadDataRelationshipsClaimingArtistData](docs/ContentClaimsCreateOperationPayloadDataRelationshipsClaimingArtistData.md)
 - [ContentClaimsCreateResource409ResponseBody](docs/ContentClaimsCreateResource409ResponseBody.md)
 - [ContentClaimsCreateSingleResourceDataDocument](docs/ContentClaimsCreateSingleResourceDataDocument.md)
 - [ContentClaimsMultiResourceDataDocument](docs/ContentClaimsMultiResourceDataDocument.md)
 - [ContentClaimsOwnersMultiRelationshipDataDocument](docs/ContentClaimsOwnersMultiRelationshipDataDocument.md)
 - [ContentClaimsOwnersMultiRelationshipObject](docs/ContentClaimsOwnersMultiRelationshipObject.md)
 - [ContentClaimsRelationships](docs/ContentClaimsRelationships.md)
 - [ContentClaimsResourceObject](docs/ContentClaimsResourceObject.md)
 - [ContentClaimsSingleResourceDataDocument](docs/ContentClaimsSingleResourceDataDocument.md)
 - [Copyright](docs/Copyright.md)
 - [CreditsArtistSingleRelationshipDataDocument](docs/CreditsArtistSingleRelationshipDataDocument.md)
 - [CreditsArtistSingleRelationshipObject](docs/CreditsArtistSingleRelationshipObject.md)
 - [CreditsAttributes](docs/CreditsAttributes.md)
 - [CreditsCategorySingleRelationshipDataDocument](docs/CreditsCategorySingleRelationshipDataDocument.md)
 - [CreditsCategorySingleRelationshipObject](docs/CreditsCategorySingleRelationshipObject.md)
 - [CreditsRelationships](docs/CreditsRelationships.md)
 - [CreditsResourceObject](docs/CreditsResourceObject.md)
 - [CreditsSingleResourceDataDocument](docs/CreditsSingleResourceDataDocument.md)
 - [Default400ResponseBody](docs/Default400ResponseBody.md)
 - [Default403ResponseBody](docs/Default403ResponseBody.md)
 - [Default403ResponseBodyErrorsInner](docs/Default403ResponseBodyErrorsInner.md)
 - [Default404ResponseBody](docs/Default404ResponseBody.md)
 - [Default405ResponseBody](docs/Default405ResponseBody.md)
 - [Default406ResponseBody](docs/Default406ResponseBody.md)
 - [Default415ResponseBody](docs/Default415ResponseBody.md)
 - [Default429ResponseBody](docs/Default429ResponseBody.md)
 - [Default500ResponseBody](docs/Default500ResponseBody.md)
 - [Default503ResponseBody](docs/Default503ResponseBody.md)
 - [DownloadLink](docs/DownloadLink.md)
 - [DownloadLinkMeta](docs/DownloadLinkMeta.md)
 - [DownloadsAttributes](docs/DownloadsAttributes.md)
 - [DownloadsMultiResourceDataDocument](docs/DownloadsMultiResourceDataDocument.md)
 - [DownloadsOwnersMultiRelationshipDataDocument](docs/DownloadsOwnersMultiRelationshipDataDocument.md)
 - [DownloadsOwnersMultiRelationshipObject](docs/DownloadsOwnersMultiRelationshipObject.md)
 - [DownloadsRelationships](docs/DownloadsRelationships.md)
 - [DownloadsResourceObject](docs/DownloadsResourceObject.md)
 - [DownloadsSingleResourceDataDocument](docs/DownloadsSingleResourceDataDocument.md)
 - [DrmData](docs/DrmData.md)
 - [DspSharingLinksAttributes](docs/DspSharingLinksAttributes.md)
 - [DspSharingLinksMultiResourceDataDocument](docs/DspSharingLinksMultiResourceDataDocument.md)
 - [DspSharingLinksRelationships](docs/DspSharingLinksRelationships.md)
 - [DspSharingLinksResourceObject](docs/DspSharingLinksResourceObject.md)
 - [DspSharingLinksSubjectResourceIdentifier](docs/DspSharingLinksSubjectResourceIdentifier.md)
 - [DspSharingLinksSubjectResourceIdentifierMeta](docs/DspSharingLinksSubjectResourceIdentifierMeta.md)
 - [DspSharingLinksSubjectSingleRelationshipDataDocument](docs/DspSharingLinksSubjectSingleRelationshipDataDocument.md)
 - [DspSharingLinksSubjectSingleRelationshipObject](docs/DspSharingLinksSubjectSingleRelationshipObject.md)
 - [DynamicModulesAttributes](docs/DynamicModulesAttributes.md)
 - [DynamicModulesItemsMultiRelationshipDataDocument](docs/DynamicModulesItemsMultiRelationshipDataDocument.md)
 - [DynamicModulesItemsMultiRelationshipObject](docs/DynamicModulesItemsMultiRelationshipObject.md)
 - [DynamicModulesItemsResourceIdentifier](docs/DynamicModulesItemsResourceIdentifier.md)
 - [DynamicModulesItemsResourceIdentifierMeta](docs/DynamicModulesItemsResourceIdentifierMeta.md)
 - [DynamicModulesMultiResourceDataDocument](docs/DynamicModulesMultiResourceDataDocument.md)
 - [DynamicModulesRelationships](docs/DynamicModulesRelationships.md)
 - [DynamicModulesResourceObject](docs/DynamicModulesResourceObject.md)
 - [DynamicModulesSeedItemResourceIdentifier](docs/DynamicModulesSeedItemResourceIdentifier.md)
 - [DynamicModulesSeedItemResourceIdentifierMeta](docs/DynamicModulesSeedItemResourceIdentifierMeta.md)
 - [DynamicModulesSeedItemSingleRelationshipDataDocument](docs/DynamicModulesSeedItemSingleRelationshipDataDocument.md)
 - [DynamicModulesSeedItemSingleRelationshipObject](docs/DynamicModulesSeedItemSingleRelationshipObject.md)
 - [DynamicModulesSingleResourceDataDocument](docs/DynamicModulesSingleResourceDataDocument.md)
 - [DynamicPagesAttributes](docs/DynamicPagesAttributes.md)
 - [DynamicPagesModulesMultiRelationshipDataDocument](docs/DynamicPagesModulesMultiRelationshipDataDocument.md)
 - [DynamicPagesModulesMultiRelationshipObject](docs/DynamicPagesModulesMultiRelationshipObject.md)
 - [DynamicPagesMultiResourceDataDocument](docs/DynamicPagesMultiResourceDataDocument.md)
 - [DynamicPagesRelationships](docs/DynamicPagesRelationships.md)
 - [DynamicPagesResourceObject](docs/DynamicPagesResourceObject.md)
 - [DynamicPagesSubjectResourceIdentifier](docs/DynamicPagesSubjectResourceIdentifier.md)
 - [DynamicPagesSubjectResourceIdentifierMeta](docs/DynamicPagesSubjectResourceIdentifierMeta.md)
 - [DynamicPagesSubjectSingleRelationshipDataDocument](docs/DynamicPagesSubjectSingleRelationshipDataDocument.md)
 - [DynamicPagesSubjectSingleRelationshipObject](docs/DynamicPagesSubjectSingleRelationshipObject.md)
 - [EditorialPromotionsAttributes](docs/EditorialPromotionsAttributes.md)
 - [EditorialPromotionsCoverArtMultiRelationshipDataDocument](docs/EditorialPromotionsCoverArtMultiRelationshipDataDocument.md)
 - [EditorialPromotionsCoverArtMultiRelationshipObject](docs/EditorialPromotionsCoverArtMultiRelationshipObject.md)
 - [EditorialPromotionsRelationships](docs/EditorialPromotionsRelationships.md)
 - [EditorialPromotionsResourceObject](docs/EditorialPromotionsResourceObject.md)
 - [EditorialPromotionsSubjectResourceIdentifier](docs/EditorialPromotionsSubjectResourceIdentifier.md)
 - [EditorialPromotionsSubjectResourceIdentifierMeta](docs/EditorialPromotionsSubjectResourceIdentifierMeta.md)
 - [EditorialPromotionsSubjectSingleRelationshipDataDocument](docs/EditorialPromotionsSubjectSingleRelationshipDataDocument.md)
 - [EditorialPromotionsSubjectSingleRelationshipObject](docs/EditorialPromotionsSubjectSingleRelationshipObject.md)
 - [EffectiveRole](docs/EffectiveRole.md)
 - [ErrorObject](docs/ErrorObject.md)
 - [ErrorObjectSource](docs/ErrorObjectSource.md)
 - [ErrorsDocument](docs/ErrorsDocument.md)
 - [ExternalLink](docs/ExternalLink.md)
 - [ExternalLinkMeta](docs/ExternalLinkMeta.md)
 - [ExternalLinkPayload](docs/ExternalLinkPayload.md)
 - [FileStatus](docs/FileStatus.md)
 - [FileUploadLink](docs/FileUploadLink.md)
 - [FileUploadLinkMeta](docs/FileUploadLinkMeta.md)
 - [FolderItemsAttributes](docs/FolderItemsAttributes.md)
 - [FolderItemsBreadcrumbMultiRelationshipDataDocument](docs/FolderItemsBreadcrumbMultiRelationshipDataDocument.md)
 - [FolderItemsBreadcrumbMultiRelationshipObject](docs/FolderItemsBreadcrumbMultiRelationshipObject.md)
 - [FolderItemsCreateOperationPayload](docs/FolderItemsCreateOperationPayload.md)
 - [FolderItemsCreateOperationPayloadData](docs/FolderItemsCreateOperationPayloadData.md)
 - [FolderItemsCreateOperationPayloadDataRelationships](docs/FolderItemsCreateOperationPayloadDataRelationships.md)
 - [FolderItemsCreateOperationPayloadDataRelationshipsParent](docs/FolderItemsCreateOperationPayloadDataRelationshipsParent.md)
 - [FolderItemsCreateOperationPayloadDataRelationshipsParentData](docs/FolderItemsCreateOperationPayloadDataRelationshipsParentData.md)
 - [FolderItemsCreateOperationPayloadDataRelationshipsSubject](docs/FolderItemsCreateOperationPayloadDataRelationshipsSubject.md)
 - [FolderItemsCreateOperationPayloadDataRelationshipsSubjectData](docs/FolderItemsCreateOperationPayloadDataRelationshipsSubjectData.md)
 - [FolderItemsCreateResource400ResponseBody](docs/FolderItemsCreateResource400ResponseBody.md)
 - [FolderItemsCreateResource400ResponseBodyErrorsInner](docs/FolderItemsCreateResource400ResponseBodyErrorsInner.md)
 - [FolderItemsCreateResource403ResponseBody](docs/FolderItemsCreateResource403ResponseBody.md)
 - [FolderItemsCreateResource403ResponseBodyErrorsInner](docs/FolderItemsCreateResource403ResponseBodyErrorsInner.md)
 - [FolderItemsCreateResource409ResponseBody](docs/FolderItemsCreateResource409ResponseBody.md)
 - [FolderItemsCreateResource503ResponseBody](docs/FolderItemsCreateResource503ResponseBody.md)
 - [FolderItemsCreateSingleResourceDataDocument](docs/FolderItemsCreateSingleResourceDataDocument.md)
 - [FolderItemsDeleteResource403ResponseBody](docs/FolderItemsDeleteResource403ResponseBody.md)
 - [FolderItemsDeleteResource503ResponseBody](docs/FolderItemsDeleteResource503ResponseBody.md)
 - [FolderItemsMultiResourceDataDocument](docs/FolderItemsMultiResourceDataDocument.md)
 - [FolderItemsOwnersMultiRelationshipDataDocument](docs/FolderItemsOwnersMultiRelationshipDataDocument.md)
 - [FolderItemsOwnersMultiRelationshipObject](docs/FolderItemsOwnersMultiRelationshipObject.md)
 - [FolderItemsParentRelationshipUpdateOperationPayload](docs/FolderItemsParentRelationshipUpdateOperationPayload.md)
 - [FolderItemsParentRelationshipUpdateOperationPayloadData](docs/FolderItemsParentRelationshipUpdateOperationPayloadData.md)
 - [FolderItemsParentSingleRelationshipDataDocument](docs/FolderItemsParentSingleRelationshipDataDocument.md)
 - [FolderItemsParentSingleRelationshipObject](docs/FolderItemsParentSingleRelationshipObject.md)
 - [FolderItemsParentUpdateResourceIdentifier](docs/FolderItemsParentUpdateResourceIdentifier.md)
 - [FolderItemsParentUpdateSingleDataRelationship400ResponseBody](docs/FolderItemsParentUpdateSingleDataRelationship400ResponseBody.md)
 - [FolderItemsParentUpdateSingleDataRelationship403ResponseBody](docs/FolderItemsParentUpdateSingleDataRelationship403ResponseBody.md)
 - [FolderItemsParentUpdateSingleDataRelationship503ResponseBody](docs/FolderItemsParentUpdateSingleDataRelationship503ResponseBody.md)
 - [FolderItemsParentUpdateSingleRelationshipDataDocument](docs/FolderItemsParentUpdateSingleRelationshipDataDocument.md)
 - [FolderItemsRelationships](docs/FolderItemsRelationships.md)
 - [FolderItemsResourceObject](docs/FolderItemsResourceObject.md)
 - [FolderItemsSharingSummarySingleRelationshipDataDocument](docs/FolderItemsSharingSummarySingleRelationshipDataDocument.md)
 - [FolderItemsSharingSummarySingleRelationshipObject](docs/FolderItemsSharingSummarySingleRelationshipObject.md)
 - [FolderItemsSingleResourceDataDocument](docs/FolderItemsSingleResourceDataDocument.md)
 - [FolderItemsSubjectResourceIdentifier](docs/FolderItemsSubjectResourceIdentifier.md)
 - [FolderItemsSubjectResourceIdentifierMeta](docs/FolderItemsSubjectResourceIdentifierMeta.md)
 - [FolderItemsSubjectSingleRelationshipDataDocument](docs/FolderItemsSubjectSingleRelationshipDataDocument.md)
 - [FolderItemsSubjectSingleRelationshipObject](docs/FolderItemsSubjectSingleRelationshipObject.md)
 - [FoldersAttributes](docs/FoldersAttributes.md)
 - [FoldersChildrenMultiRelationshipDataDocument](docs/FoldersChildrenMultiRelationshipDataDocument.md)
 - [FoldersChildrenMultiRelationshipObject](docs/FoldersChildrenMultiRelationshipObject.md)
 - [FoldersCreateOperationPayload](docs/FoldersCreateOperationPayload.md)
 - [FoldersCreateOperationPayloadData](docs/FoldersCreateOperationPayloadData.md)
 - [FoldersCreateOperationPayloadDataAttributes](docs/FoldersCreateOperationPayloadDataAttributes.md)
 - [FoldersCreateOperationPayloadDataRelationships](docs/FoldersCreateOperationPayloadDataRelationships.md)
 - [FoldersCreateOperationPayloadDataRelationshipsLocation](docs/FoldersCreateOperationPayloadDataRelationshipsLocation.md)
 - [FoldersCreateOperationPayloadDataRelationshipsParent](docs/FoldersCreateOperationPayloadDataRelationshipsParent.md)
 - [FoldersCreateResource400ResponseBody](docs/FoldersCreateResource400ResponseBody.md)
 - [FoldersCreateResource400ResponseBodyErrorsInner](docs/FoldersCreateResource400ResponseBodyErrorsInner.md)
 - [FoldersCreateResource403ResponseBody](docs/FoldersCreateResource403ResponseBody.md)
 - [FoldersCreateResource503ResponseBody](docs/FoldersCreateResource503ResponseBody.md)
 - [FoldersCreateSingleResourceDataDocument](docs/FoldersCreateSingleResourceDataDocument.md)
 - [FoldersDeleteResource400ResponseBody](docs/FoldersDeleteResource400ResponseBody.md)
 - [FoldersDeleteResource400ResponseBodyErrorsInner](docs/FoldersDeleteResource400ResponseBodyErrorsInner.md)
 - [FoldersDeleteResource403ResponseBody](docs/FoldersDeleteResource403ResponseBody.md)
 - [FoldersDeleteResource409ResponseBody](docs/FoldersDeleteResource409ResponseBody.md)
 - [FoldersDeleteResource503ResponseBody](docs/FoldersDeleteResource503ResponseBody.md)
 - [FoldersLocationIdentifier](docs/FoldersLocationIdentifier.md)
 - [FoldersLocationSingleRelationshipDataDocument](docs/FoldersLocationSingleRelationshipDataDocument.md)
 - [FoldersLocationSingleRelationshipObject](docs/FoldersLocationSingleRelationshipObject.md)
 - [FoldersMultiResourceDataDocument](docs/FoldersMultiResourceDataDocument.md)
 - [FoldersOwnersMultiRelationshipDataDocument](docs/FoldersOwnersMultiRelationshipDataDocument.md)
 - [FoldersOwnersMultiRelationshipObject](docs/FoldersOwnersMultiRelationshipObject.md)
 - [FoldersParentIdentifier](docs/FoldersParentIdentifier.md)
 - [FoldersParentSingleRelationshipDataDocument](docs/FoldersParentSingleRelationshipDataDocument.md)
 - [FoldersParentSingleRelationshipObject](docs/FoldersParentSingleRelationshipObject.md)
 - [FoldersPreviewMultiRelationshipDataDocument](docs/FoldersPreviewMultiRelationshipDataDocument.md)
 - [FoldersPreviewMultiRelationshipObject](docs/FoldersPreviewMultiRelationshipObject.md)
 - [FoldersRelationships](docs/FoldersRelationships.md)
 - [FoldersResourceObject](docs/FoldersResourceObject.md)
 - [FoldersSingleResourceDataDocument](docs/FoldersSingleResourceDataDocument.md)
 - [FoldersUpdateOperationPayload](docs/FoldersUpdateOperationPayload.md)
 - [FoldersUpdateOperationPayloadData](docs/FoldersUpdateOperationPayloadData.md)
 - [FoldersUpdateOperationPayloadDataAttributes](docs/FoldersUpdateOperationPayloadDataAttributes.md)
 - [FoldersUpdateResource400ResponseBody](docs/FoldersUpdateResource400ResponseBody.md)
 - [FoldersUpdateResource403ResponseBody](docs/FoldersUpdateResource403ResponseBody.md)
 - [FoldersUpdateResource503ResponseBody](docs/FoldersUpdateResource503ResponseBody.md)
 - [FoldersUpdateSingleResourceDataDocument](docs/FoldersUpdateSingleResourceDataDocument.md)
 - [GenresAttributes](docs/GenresAttributes.md)
 - [GenresMultiResourceDataDocument](docs/GenresMultiResourceDataDocument.md)
 - [GenresResourceObject](docs/GenresResourceObject.md)
 - [GenresSingleResourceDataDocument](docs/GenresSingleResourceDataDocument.md)
 - [GroupsAttributes](docs/GroupsAttributes.md)
 - [GroupsMultiResourceDataDocument](docs/GroupsMultiResourceDataDocument.md)
 - [GroupsResourceObject](docs/GroupsResourceObject.md)
 - [GroupsSingleResourceDataDocument](docs/GroupsSingleResourceDataDocument.md)
 - [Idempotency409ResponseBody](docs/Idempotency409ResponseBody.md)
 - [Idempotency409ResponseBodyErrorsInner](docs/Idempotency409ResponseBodyErrorsInner.md)
 - [Idempotency422ResponseBody](docs/Idempotency422ResponseBody.md)
 - [IncludedInner](docs/IncludedInner.md)
 - [InstallationsAttributes](docs/InstallationsAttributes.md)
 - [InstallationsCreateOperationPayload](docs/InstallationsCreateOperationPayload.md)
 - [InstallationsCreateOperationPayloadData](docs/InstallationsCreateOperationPayloadData.md)
 - [InstallationsCreateOperationPayloadDataAttributes](docs/InstallationsCreateOperationPayloadDataAttributes.md)
 - [InstallationsCreateSingleResourceDataDocument](docs/InstallationsCreateSingleResourceDataDocument.md)
 - [InstallationsMultiResourceDataDocument](docs/InstallationsMultiResourceDataDocument.md)
 - [InstallationsOfflineInventoryItemIdentifier](docs/InstallationsOfflineInventoryItemIdentifier.md)
 - [InstallationsOfflineInventoryMultiRelationshipDataDocument](docs/InstallationsOfflineInventoryMultiRelationshipDataDocument.md)
 - [InstallationsOfflineInventoryMultiRelationshipObject](docs/InstallationsOfflineInventoryMultiRelationshipObject.md)
 - [InstallationsOfflineInventoryRelationshipAddOperationPayload](docs/InstallationsOfflineInventoryRelationshipAddOperationPayload.md)
 - [InstallationsOfflineInventoryRelationshipRemoveOperationPayload](docs/InstallationsOfflineInventoryRelationshipRemoveOperationPayload.md)
 - [InstallationsOfflineInventoryResourceIdentifier](docs/InstallationsOfflineInventoryResourceIdentifier.md)
 - [InstallationsOfflineInventoryResourceIdentifierMeta](docs/InstallationsOfflineInventoryResourceIdentifierMeta.md)
 - [InstallationsOwnersMultiRelationshipDataDocument](docs/InstallationsOwnersMultiRelationshipDataDocument.md)
 - [InstallationsOwnersMultiRelationshipObject](docs/InstallationsOwnersMultiRelationshipObject.md)
 - [InstallationsRelationships](docs/InstallationsRelationships.md)
 - [InstallationsResourceObject](docs/InstallationsResourceObject.md)
 - [InstallationsSingleResourceDataDocument](docs/InstallationsSingleResourceDataDocument.md)
 - [Item](docs/Item.md)
 - [ItemArtwork](docs/ItemArtwork.md)
 - [ItemVariation](docs/ItemVariation.md)
 - [LegacyBarcodeId](docs/LegacyBarcodeId.md)
 - [LegacySource](docs/LegacySource.md)
 - [LinkObject](docs/LinkObject.md)
 - [Links](docs/Links.md)
 - [LinksMeta](docs/LinksMeta.md)
 - [LyricsAttributes](docs/LyricsAttributes.md)
 - [LyricsCreateOperationPayload](docs/LyricsCreateOperationPayload.md)
 - [LyricsCreateOperationPayloadData](docs/LyricsCreateOperationPayloadData.md)
 - [LyricsCreateOperationPayloadDataAttributes](docs/LyricsCreateOperationPayloadDataAttributes.md)
 - [LyricsCreateOperationPayloadDataRelationships](docs/LyricsCreateOperationPayloadDataRelationships.md)
 - [LyricsCreateOperationPayloadDataRelationshipsTrack](docs/LyricsCreateOperationPayloadDataRelationshipsTrack.md)
 - [LyricsCreateOperationPayloadDataRelationshipsTrackData](docs/LyricsCreateOperationPayloadDataRelationshipsTrackData.md)
 - [LyricsCreateOperationPayloadMeta](docs/LyricsCreateOperationPayloadMeta.md)
 - [LyricsCreateResource409ResponseBody](docs/LyricsCreateResource409ResponseBody.md)
 - [LyricsCreateSingleResourceDataDocument](docs/LyricsCreateSingleResourceDataDocument.md)
 - [LyricsOwnersMultiRelationshipDataDocument](docs/LyricsOwnersMultiRelationshipDataDocument.md)
 - [LyricsOwnersMultiRelationshipObject](docs/LyricsOwnersMultiRelationshipObject.md)
 - [LyricsProvider](docs/LyricsProvider.md)
 - [LyricsRelationships](docs/LyricsRelationships.md)
 - [LyricsResourceObject](docs/LyricsResourceObject.md)
 - [LyricsSingleResourceDataDocument](docs/LyricsSingleResourceDataDocument.md)
 - [LyricsTrackResourceIdentifier](docs/LyricsTrackResourceIdentifier.md)
 - [LyricsTrackResourceIdentifierMeta](docs/LyricsTrackResourceIdentifierMeta.md)
 - [LyricsTrackSingleRelationshipDataDocument](docs/LyricsTrackSingleRelationshipDataDocument.md)
 - [LyricsTrackSingleRelationshipObject](docs/LyricsTrackSingleRelationshipObject.md)
 - [LyricsUpdateOperationPayload](docs/LyricsUpdateOperationPayload.md)
 - [LyricsUpdateOperationPayloadData](docs/LyricsUpdateOperationPayloadData.md)
 - [LyricsUpdateOperationPayloadDataAttributes](docs/LyricsUpdateOperationPayloadDataAttributes.md)
 - [ManualArtistClaimsAttributes](docs/ManualArtistClaimsAttributes.md)
 - [ManualArtistClaimsCreateOperationPayload](docs/ManualArtistClaimsCreateOperationPayload.md)
 - [ManualArtistClaimsCreateOperationPayloadData](docs/ManualArtistClaimsCreateOperationPayloadData.md)
 - [ManualArtistClaimsCreateOperationPayloadDataAttributes](docs/ManualArtistClaimsCreateOperationPayloadDataAttributes.md)
 - [ManualArtistClaimsCreateSingleResourceDataDocument](docs/ManualArtistClaimsCreateSingleResourceDataDocument.md)
 - [ManualArtistClaimsExternalLink](docs/ManualArtistClaimsExternalLink.md)
 - [ManualArtistClaimsResourceObject](docs/ManualArtistClaimsResourceObject.md)
 - [MissingTermsMeta](docs/MissingTermsMeta.md)
 - [MutationResponseDocument](docs/MutationResponseDocument.md)
 - [OfflineTasksAttributes](docs/OfflineTasksAttributes.md)
 - [OfflineTasksCollectionResourceIdentifier](docs/OfflineTasksCollectionResourceIdentifier.md)
 - [OfflineTasksCollectionResourceIdentifierMeta](docs/OfflineTasksCollectionResourceIdentifierMeta.md)
 - [OfflineTasksCollectionSingleRelationshipDataDocument](docs/OfflineTasksCollectionSingleRelationshipDataDocument.md)
 - [OfflineTasksCollectionSingleRelationshipObject](docs/OfflineTasksCollectionSingleRelationshipObject.md)
 - [OfflineTasksItemResourceIdentifier](docs/OfflineTasksItemResourceIdentifier.md)
 - [OfflineTasksItemResourceIdentifierMeta](docs/OfflineTasksItemResourceIdentifierMeta.md)
 - [OfflineTasksItemSingleRelationshipDataDocument](docs/OfflineTasksItemSingleRelationshipDataDocument.md)
 - [OfflineTasksItemSingleRelationshipObject](docs/OfflineTasksItemSingleRelationshipObject.md)
 - [OfflineTasksMultiResourceDataDocument](docs/OfflineTasksMultiResourceDataDocument.md)
 - [OfflineTasksOwnersMultiRelationshipDataDocument](docs/OfflineTasksOwnersMultiRelationshipDataDocument.md)
 - [OfflineTasksOwnersMultiRelationshipObject](docs/OfflineTasksOwnersMultiRelationshipObject.md)
 - [OfflineTasksRelationships](docs/OfflineTasksRelationships.md)
 - [OfflineTasksResourceObject](docs/OfflineTasksResourceObject.md)
 - [OfflineTasksSingleResourceDataDocument](docs/OfflineTasksSingleResourceDataDocument.md)
 - [OfflineTasksUpdateOperationPayload](docs/OfflineTasksUpdateOperationPayload.md)
 - [OfflineTasksUpdateOperationPayloadData](docs/OfflineTasksUpdateOperationPayloadData.md)
 - [OfflineTasksUpdateOperationPayloadDataAttributes](docs/OfflineTasksUpdateOperationPayloadDataAttributes.md)
 - [OneTimePriceBilling](docs/OneTimePriceBilling.md)
 - [PlayQueuesAttributes](docs/PlayQueuesAttributes.md)
 - [PlayQueuesChangeEventStreamSingleRelationshipDataDocument](docs/PlayQueuesChangeEventStreamSingleRelationshipDataDocument.md)
 - [PlayQueuesChangeEventStreamSingleRelationshipObject](docs/PlayQueuesChangeEventStreamSingleRelationshipObject.md)
 - [PlayQueuesCreateOperationPayload](docs/PlayQueuesCreateOperationPayload.md)
 - [PlayQueuesCreateOperationPayloadData](docs/PlayQueuesCreateOperationPayloadData.md)
 - [PlayQueuesCreateSingleResourceDataDocument](docs/PlayQueuesCreateSingleResourceDataDocument.md)
 - [PlayQueuesCreateSingleResourceDataDocumentMeta](docs/PlayQueuesCreateSingleResourceDataDocumentMeta.md)
 - [PlayQueuesCurrentRelationshipUpdateOperationPayload](docs/PlayQueuesCurrentRelationshipUpdateOperationPayload.md)
 - [PlayQueuesCurrentRelationshipUpdateOperationPayloadData](docs/PlayQueuesCurrentRelationshipUpdateOperationPayloadData.md)
 - [PlayQueuesCurrentRelationshipUpdateOperationPayloadDataMeta](docs/PlayQueuesCurrentRelationshipUpdateOperationPayloadDataMeta.md)
 - [PlayQueuesCurrentResourceIdentifier](docs/PlayQueuesCurrentResourceIdentifier.md)
 - [PlayQueuesCurrentResourceIdentifierMeta](docs/PlayQueuesCurrentResourceIdentifierMeta.md)
 - [PlayQueuesCurrentSingleRelationshipDataDocument](docs/PlayQueuesCurrentSingleRelationshipDataDocument.md)
 - [PlayQueuesCurrentSingleRelationshipObject](docs/PlayQueuesCurrentSingleRelationshipObject.md)
 - [PlayQueuesCurrentUpdateResourceIdentifier](docs/PlayQueuesCurrentUpdateResourceIdentifier.md)
 - [PlayQueuesCurrentUpdateResourceIdentifierMeta](docs/PlayQueuesCurrentUpdateResourceIdentifierMeta.md)
 - [PlayQueuesCurrentUpdateSingleRelationshipDataDocument](docs/PlayQueuesCurrentUpdateSingleRelationshipDataDocument.md)
 - [PlayQueuesCurrentUpdateSingleRelationshipDataDocumentMeta](docs/PlayQueuesCurrentUpdateSingleRelationshipDataDocumentMeta.md)
 - [PlayQueuesFutureAddMultiRelationshipDataDocument](docs/PlayQueuesFutureAddMultiRelationshipDataDocument.md)
 - [PlayQueuesFutureAddMultiRelationshipDataDocumentMeta](docs/PlayQueuesFutureAddMultiRelationshipDataDocumentMeta.md)
 - [PlayQueuesFutureAddResourceIdentifier](docs/PlayQueuesFutureAddResourceIdentifier.md)
 - [PlayQueuesFutureMultiRelationshipDataDocument](docs/PlayQueuesFutureMultiRelationshipDataDocument.md)
 - [PlayQueuesFutureMultiRelationshipObject](docs/PlayQueuesFutureMultiRelationshipObject.md)
 - [PlayQueuesFutureRelationshipAddOperationPayload](docs/PlayQueuesFutureRelationshipAddOperationPayload.md)
 - [PlayQueuesFutureRelationshipAddOperationPayloadData](docs/PlayQueuesFutureRelationshipAddOperationPayloadData.md)
 - [PlayQueuesFutureRelationshipAddOperationPayloadMeta](docs/PlayQueuesFutureRelationshipAddOperationPayloadMeta.md)
 - [PlayQueuesFutureRelationshipRemoveOperationPayload](docs/PlayQueuesFutureRelationshipRemoveOperationPayload.md)
 - [PlayQueuesFutureRelationshipRemoveOperationPayloadData](docs/PlayQueuesFutureRelationshipRemoveOperationPayloadData.md)
 - [PlayQueuesFutureRelationshipRemoveOperationPayloadDataMeta](docs/PlayQueuesFutureRelationshipRemoveOperationPayloadDataMeta.md)
 - [PlayQueuesFutureRelationshipSource](docs/PlayQueuesFutureRelationshipSource.md)
 - [PlayQueuesFutureRelationshipUpdateOperationPayload](docs/PlayQueuesFutureRelationshipUpdateOperationPayload.md)
 - [PlayQueuesFutureRelationshipUpdateOperationPayloadData](docs/PlayQueuesFutureRelationshipUpdateOperationPayloadData.md)
 - [PlayQueuesFutureRelationshipUpdateOperationPayloadDataMeta](docs/PlayQueuesFutureRelationshipUpdateOperationPayloadDataMeta.md)
 - [PlayQueuesFutureRelationshipUpdateOperationPayloadMeta](docs/PlayQueuesFutureRelationshipUpdateOperationPayloadMeta.md)
 - [PlayQueuesFutureResourceIdentifier](docs/PlayQueuesFutureResourceIdentifier.md)
 - [PlayQueuesFutureResourceIdentifierMeta](docs/PlayQueuesFutureResourceIdentifierMeta.md)
 - [PlayQueuesFutureUpdateMultiRelationshipDataDocument](docs/PlayQueuesFutureUpdateMultiRelationshipDataDocument.md)
 - [PlayQueuesFutureUpdateMultiRelationshipDataDocumentMeta](docs/PlayQueuesFutureUpdateMultiRelationshipDataDocumentMeta.md)
 - [PlayQueuesFutureUpdateResourceIdentifier](docs/PlayQueuesFutureUpdateResourceIdentifier.md)
 - [PlayQueuesMultiResourceDataDocument](docs/PlayQueuesMultiResourceDataDocument.md)
 - [PlayQueuesOwnersMultiRelationshipDataDocument](docs/PlayQueuesOwnersMultiRelationshipDataDocument.md)
 - [PlayQueuesOwnersMultiRelationshipObject](docs/PlayQueuesOwnersMultiRelationshipObject.md)
 - [PlayQueuesPastMultiRelationshipDataDocument](docs/PlayQueuesPastMultiRelationshipDataDocument.md)
 - [PlayQueuesPastMultiRelationshipObject](docs/PlayQueuesPastMultiRelationshipObject.md)
 - [PlayQueuesPastResourceIdentifier](docs/PlayQueuesPastResourceIdentifier.md)
 - [PlayQueuesPastResourceIdentifierMeta](docs/PlayQueuesPastResourceIdentifierMeta.md)
 - [PlayQueuesRelationships](docs/PlayQueuesRelationships.md)
 - [PlayQueuesResourceObject](docs/PlayQueuesResourceObject.md)
 - [PlayQueuesSingleResourceDataDocument](docs/PlayQueuesSingleResourceDataDocument.md)
 - [PlayQueuesUpdateOperationCurrent](docs/PlayQueuesUpdateOperationCurrent.md)
 - [PlayQueuesUpdateOperationCurrentMeta](docs/PlayQueuesUpdateOperationCurrentMeta.md)
 - [PlayQueuesUpdateOperationFuture](docs/PlayQueuesUpdateOperationFuture.md)
 - [PlayQueuesUpdateOperationFutureData](docs/PlayQueuesUpdateOperationFutureData.md)
 - [PlayQueuesUpdateOperationFutureMeta](docs/PlayQueuesUpdateOperationFutureMeta.md)
 - [PlayQueuesUpdateOperationPayload](docs/PlayQueuesUpdateOperationPayload.md)
 - [PlayQueuesUpdateOperationPayloadData](docs/PlayQueuesUpdateOperationPayloadData.md)
 - [PlayQueuesUpdateOperationPayloadDataAttributes](docs/PlayQueuesUpdateOperationPayloadDataAttributes.md)
 - [PlayQueuesUpdateOperationPayloadDataRelationships](docs/PlayQueuesUpdateOperationPayloadDataRelationships.md)
 - [PlayQueuesUpdateSingleResourceDataDocument](docs/PlayQueuesUpdateSingleResourceDataDocument.md)
 - [PlayQueuesUpdateSingleResourceDataDocumentMeta](docs/PlayQueuesUpdateSingleResourceDataDocumentMeta.md)
 - [PlaylistGenerationProgress](docs/PlaylistGenerationProgress.md)
 - [PlaylistGenerationSchedulesAttributes](docs/PlaylistGenerationSchedulesAttributes.md)
 - [PlaylistGenerationSchedulesCreateOperationPayload](docs/PlaylistGenerationSchedulesCreateOperationPayload.md)
 - [PlaylistGenerationSchedulesCreateOperationPayloadData](docs/PlaylistGenerationSchedulesCreateOperationPayloadData.md)
 - [PlaylistGenerationSchedulesCreateOperationPayloadDataAttributes](docs/PlaylistGenerationSchedulesCreateOperationPayloadDataAttributes.md)
 - [PlaylistGenerationSchedulesCreateOperationPayloadDataRelationships](docs/PlaylistGenerationSchedulesCreateOperationPayloadDataRelationships.md)
 - [PlaylistGenerationSchedulesCreateOperationPayloadDataRelationshipsPlaylist](docs/PlaylistGenerationSchedulesCreateOperationPayloadDataRelationshipsPlaylist.md)
 - [PlaylistGenerationSchedulesCreateOperationPayloadDataRelationshipsPlaylistData](docs/PlaylistGenerationSchedulesCreateOperationPayloadDataRelationshipsPlaylistData.md)
 - [PlaylistGenerationSchedulesCreateResource403ResponseBody](docs/PlaylistGenerationSchedulesCreateResource403ResponseBody.md)
 - [PlaylistGenerationSchedulesCreateResource403ResponseBodyErrorsInner](docs/PlaylistGenerationSchedulesCreateResource403ResponseBodyErrorsInner.md)
 - [PlaylistGenerationSchedulesCreateResource409ResponseBody](docs/PlaylistGenerationSchedulesCreateResource409ResponseBody.md)
 - [PlaylistGenerationSchedulesCreateSingleResourceDataDocument](docs/PlaylistGenerationSchedulesCreateSingleResourceDataDocument.md)
 - [PlaylistGenerationSchedulesMultiResourceDataDocument](docs/PlaylistGenerationSchedulesMultiResourceDataDocument.md)
 - [PlaylistGenerationSchedulesPlaylistSingleRelationshipDataDocument](docs/PlaylistGenerationSchedulesPlaylistSingleRelationshipDataDocument.md)
 - [PlaylistGenerationSchedulesPlaylistSingleRelationshipObject](docs/PlaylistGenerationSchedulesPlaylistSingleRelationshipObject.md)
 - [PlaylistGenerationSchedulesRelationships](docs/PlaylistGenerationSchedulesRelationships.md)
 - [PlaylistGenerationSchedulesResourceObject](docs/PlaylistGenerationSchedulesResourceObject.md)
 - [PlaylistGenerationSchedulesSingleResourceDataDocument](docs/PlaylistGenerationSchedulesSingleResourceDataDocument.md)
 - [PlaylistGenerationSchedulesUpdateOperationPayload](docs/PlaylistGenerationSchedulesUpdateOperationPayload.md)
 - [PlaylistGenerationSchedulesUpdateOperationPayloadData](docs/PlaylistGenerationSchedulesUpdateOperationPayloadData.md)
 - [PlaylistGenerationSchedulesUpdateOperationPayloadDataAttributes](docs/PlaylistGenerationSchedulesUpdateOperationPayloadDataAttributes.md)
 - [PlaylistGenerationSchedulesUpdateResource409ResponseBody](docs/PlaylistGenerationSchedulesUpdateResource409ResponseBody.md)
 - [PlaylistGenerationSchedulesUpdateSingleResourceDataDocument](docs/PlaylistGenerationSchedulesUpdateSingleResourceDataDocument.md)
 - [PlaylistGenerationsAttributes](docs/PlaylistGenerationsAttributes.md)
 - [PlaylistGenerationsBaseGenerationSingleRelationshipDataDocument](docs/PlaylistGenerationsBaseGenerationSingleRelationshipDataDocument.md)
 - [PlaylistGenerationsBaseGenerationSingleRelationshipObject](docs/PlaylistGenerationsBaseGenerationSingleRelationshipObject.md)
 - [PlaylistGenerationsCreateOperationPayload](docs/PlaylistGenerationsCreateOperationPayload.md)
 - [PlaylistGenerationsCreateOperationPayloadData](docs/PlaylistGenerationsCreateOperationPayloadData.md)
 - [PlaylistGenerationsCreateOperationPayloadDataAttributes](docs/PlaylistGenerationsCreateOperationPayloadDataAttributes.md)
 - [PlaylistGenerationsCreateOperationPayloadDataRelationships](docs/PlaylistGenerationsCreateOperationPayloadDataRelationships.md)
 - [PlaylistGenerationsCreateOperationPayloadDataRelationshipsBaseGeneration](docs/PlaylistGenerationsCreateOperationPayloadDataRelationshipsBaseGeneration.md)
 - [PlaylistGenerationsCreateOperationPayloadDataRelationshipsBaseGenerationData](docs/PlaylistGenerationsCreateOperationPayloadDataRelationshipsBaseGenerationData.md)
 - [PlaylistGenerationsCreateOperationPayloadDataRelationshipsPlaylist](docs/PlaylistGenerationsCreateOperationPayloadDataRelationshipsPlaylist.md)
 - [PlaylistGenerationsCreateOperationPayloadDataRelationshipsPlaylistData](docs/PlaylistGenerationsCreateOperationPayloadDataRelationshipsPlaylistData.md)
 - [PlaylistGenerationsCreateResource409ResponseBody](docs/PlaylistGenerationsCreateResource409ResponseBody.md)
 - [PlaylistGenerationsCreateResource409ResponseBodyErrorsInner](docs/PlaylistGenerationsCreateResource409ResponseBodyErrorsInner.md)
 - [PlaylistGenerationsCreateSingleResourceDataDocument](docs/PlaylistGenerationsCreateSingleResourceDataDocument.md)
 - [PlaylistGenerationsMultiResourceDataDocument](docs/PlaylistGenerationsMultiResourceDataDocument.md)
 - [PlaylistGenerationsPlaylistSingleRelationshipDataDocument](docs/PlaylistGenerationsPlaylistSingleRelationshipDataDocument.md)
 - [PlaylistGenerationsPlaylistSingleRelationshipObject](docs/PlaylistGenerationsPlaylistSingleRelationshipObject.md)
 - [PlaylistGenerationsRelationships](docs/PlaylistGenerationsRelationships.md)
 - [PlaylistGenerationsResourceObject](docs/PlaylistGenerationsResourceObject.md)
 - [PlaylistGenerationsSingleResourceDataDocument](docs/PlaylistGenerationsSingleResourceDataDocument.md)
 - [PlaylistGenerationsTrackPreferencesAddMultiDataRelationshipWithResponse409ResponseBody](docs/PlaylistGenerationsTrackPreferencesAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [PlaylistGenerationsTrackPreferencesAddMultiRelationshipDataDocument](docs/PlaylistGenerationsTrackPreferencesAddMultiRelationshipDataDocument.md)
 - [PlaylistGenerationsTrackPreferencesAddMultiRelationshipDataDocumentMeta](docs/PlaylistGenerationsTrackPreferencesAddMultiRelationshipDataDocumentMeta.md)
 - [PlaylistGenerationsTrackPreferencesAddResourceIdentifier](docs/PlaylistGenerationsTrackPreferencesAddResourceIdentifier.md)
 - [PlaylistGenerationsTrackPreferencesAddResourceIdentifierMeta](docs/PlaylistGenerationsTrackPreferencesAddResourceIdentifierMeta.md)
 - [PlaylistGenerationsTrackPreferencesMultiRelationshipDataDocument](docs/PlaylistGenerationsTrackPreferencesMultiRelationshipDataDocument.md)
 - [PlaylistGenerationsTrackPreferencesMultiRelationshipDataDocumentMeta](docs/PlaylistGenerationsTrackPreferencesMultiRelationshipDataDocumentMeta.md)
 - [PlaylistGenerationsTrackPreferencesMultiRelationshipObject](docs/PlaylistGenerationsTrackPreferencesMultiRelationshipObject.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipAddOperationPayload](docs/PlaylistGenerationsTrackPreferencesRelationshipAddOperationPayload.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipPayloadData](docs/PlaylistGenerationsTrackPreferencesRelationshipPayloadData.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipPayloadDataMeta](docs/PlaylistGenerationsTrackPreferencesRelationshipPayloadDataMeta.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipPayloadMeta](docs/PlaylistGenerationsTrackPreferencesRelationshipPayloadMeta.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipRemoveOperationPayload](docs/PlaylistGenerationsTrackPreferencesRelationshipRemoveOperationPayload.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipRemoveOperationPayloadData](docs/PlaylistGenerationsTrackPreferencesRelationshipRemoveOperationPayloadData.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipUpdateOperationPayload](docs/PlaylistGenerationsTrackPreferencesRelationshipUpdateOperationPayload.md)
 - [PlaylistGenerationsTrackPreferencesRelationshipUpdateOperationPayloadMeta](docs/PlaylistGenerationsTrackPreferencesRelationshipUpdateOperationPayloadMeta.md)
 - [PlaylistGenerationsTrackPreferencesRemoveMultiDataRelationship409ResponseBody](docs/PlaylistGenerationsTrackPreferencesRemoveMultiDataRelationship409ResponseBody.md)
 - [PlaylistGenerationsTrackPreferencesResourceIdentifier](docs/PlaylistGenerationsTrackPreferencesResourceIdentifier.md)
 - [PlaylistGenerationsTrackPreferencesResourceIdentifierMeta](docs/PlaylistGenerationsTrackPreferencesResourceIdentifierMeta.md)
 - [PlaylistGenerationsTrackPreferencesUpdateMultiDataRelationship409ResponseBody](docs/PlaylistGenerationsTrackPreferencesUpdateMultiDataRelationship409ResponseBody.md)
 - [PlaylistGenerationsTrackPreferencesUpdateMultiRelationshipDataDocument](docs/PlaylistGenerationsTrackPreferencesUpdateMultiRelationshipDataDocument.md)
 - [PlaylistGenerationsTrackPreferencesUpdateMultiRelationshipDataDocumentMeta](docs/PlaylistGenerationsTrackPreferencesUpdateMultiRelationshipDataDocumentMeta.md)
 - [PlaylistGenerationsTrackPreferencesUpdateResourceIdentifier](docs/PlaylistGenerationsTrackPreferencesUpdateResourceIdentifier.md)
 - [PlaylistGenerationsTrackPreferencesUpdateResourceIdentifierMeta](docs/PlaylistGenerationsTrackPreferencesUpdateResourceIdentifierMeta.md)
 - [PlaylistsAttributes](docs/PlaylistsAttributes.md)
 - [PlaylistsCollaboratorProfilesMultiRelationshipDataDocument](docs/PlaylistsCollaboratorProfilesMultiRelationshipDataDocument.md)
 - [PlaylistsCollaboratorProfilesMultiRelationshipObject](docs/PlaylistsCollaboratorProfilesMultiRelationshipObject.md)
 - [PlaylistsCollaboratorProfilesRelationshipRemoveOperationPayload](docs/PlaylistsCollaboratorProfilesRelationshipRemoveOperationPayload.md)
 - [PlaylistsCollaboratorProfilesRelationshipRemoveOperationPayloadData](docs/PlaylistsCollaboratorProfilesRelationshipRemoveOperationPayloadData.md)
 - [PlaylistsCollaboratorsMultiRelationshipDataDocument](docs/PlaylistsCollaboratorsMultiRelationshipDataDocument.md)
 - [PlaylistsCollaboratorsMultiRelationshipObject](docs/PlaylistsCollaboratorsMultiRelationshipObject.md)
 - [PlaylistsCoverArtMultiRelationshipDataDocument](docs/PlaylistsCoverArtMultiRelationshipDataDocument.md)
 - [PlaylistsCoverArtMultiRelationshipObject](docs/PlaylistsCoverArtMultiRelationshipObject.md)
 - [PlaylistsCoverArtRelationshipUpdateOperationPayload](docs/PlaylistsCoverArtRelationshipUpdateOperationPayload.md)
 - [PlaylistsCoverArtRelationshipUpdateOperationPayloadData](docs/PlaylistsCoverArtRelationshipUpdateOperationPayloadData.md)
 - [PlaylistsCreateOperationPayload](docs/PlaylistsCreateOperationPayload.md)
 - [PlaylistsCreateOperationPayloadData](docs/PlaylistsCreateOperationPayloadData.md)
 - [PlaylistsCreateOperationPayloadDataAttributes](docs/PlaylistsCreateOperationPayloadDataAttributes.md)
 - [PlaylistsCreateSingleResourceDataDocument](docs/PlaylistsCreateSingleResourceDataDocument.md)
 - [PlaylistsCuratorsMultiRelationshipDataDocument](docs/PlaylistsCuratorsMultiRelationshipDataDocument.md)
 - [PlaylistsCuratorsMultiRelationshipObject](docs/PlaylistsCuratorsMultiRelationshipObject.md)
 - [PlaylistsItemsAddMultiDataRelationshipWithResponse409ResponseBody](docs/PlaylistsItemsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [PlaylistsItemsAddMultiDataRelationshipWithResponse409ResponseBodyErrorsInner](docs/PlaylistsItemsAddMultiDataRelationshipWithResponse409ResponseBodyErrorsInner.md)
 - [PlaylistsItemsAddMultiRelationshipDataDocument](docs/PlaylistsItemsAddMultiRelationshipDataDocument.md)
 - [PlaylistsItemsAddMultiRelationshipDataDocumentMeta](docs/PlaylistsItemsAddMultiRelationshipDataDocumentMeta.md)
 - [PlaylistsItemsAddResourceIdentifier](docs/PlaylistsItemsAddResourceIdentifier.md)
 - [PlaylistsItemsAddResourceIdentifierMeta](docs/PlaylistsItemsAddResourceIdentifierMeta.md)
 - [PlaylistsItemsMultiRelationshipDataDocument](docs/PlaylistsItemsMultiRelationshipDataDocument.md)
 - [PlaylistsItemsMultiRelationshipObject](docs/PlaylistsItemsMultiRelationshipObject.md)
 - [PlaylistsItemsRelationshipAddOperationPayload](docs/PlaylistsItemsRelationshipAddOperationPayload.md)
 - [PlaylistsItemsRelationshipAddOperationPayloadData](docs/PlaylistsItemsRelationshipAddOperationPayloadData.md)
 - [PlaylistsItemsRelationshipAddOperationPayloadDataMeta](docs/PlaylistsItemsRelationshipAddOperationPayloadDataMeta.md)
 - [PlaylistsItemsRelationshipAddOperationPayloadMeta](docs/PlaylistsItemsRelationshipAddOperationPayloadMeta.md)
 - [PlaylistsItemsRelationshipAddOperationResponseMetaSkippedItem](docs/PlaylistsItemsRelationshipAddOperationResponseMetaSkippedItem.md)
 - [PlaylistsItemsRelationshipRemoveOperationPayload](docs/PlaylistsItemsRelationshipRemoveOperationPayload.md)
 - [PlaylistsItemsRelationshipRemoveOperationPayloadData](docs/PlaylistsItemsRelationshipRemoveOperationPayloadData.md)
 - [PlaylistsItemsRelationshipRemoveOperationPayloadDataMeta](docs/PlaylistsItemsRelationshipRemoveOperationPayloadDataMeta.md)
 - [PlaylistsItemsRelationshipUpdateOperationPayload](docs/PlaylistsItemsRelationshipUpdateOperationPayload.md)
 - [PlaylistsItemsRelationshipUpdateOperationPayloadData](docs/PlaylistsItemsRelationshipUpdateOperationPayloadData.md)
 - [PlaylistsItemsRelationshipUpdateOperationPayloadDataMeta](docs/PlaylistsItemsRelationshipUpdateOperationPayloadDataMeta.md)
 - [PlaylistsItemsRelationshipUpdateOperationPayloadMeta](docs/PlaylistsItemsRelationshipUpdateOperationPayloadMeta.md)
 - [PlaylistsItemsRelationshipUpdateOperationPayloadMetaAnyOf](docs/PlaylistsItemsRelationshipUpdateOperationPayloadMetaAnyOf.md)
 - [PlaylistsItemsRelationshipUpdateOperationPayloadMetaAnyOf1](docs/PlaylistsItemsRelationshipUpdateOperationPayloadMetaAnyOf1.md)
 - [PlaylistsItemsResourceIdentifier](docs/PlaylistsItemsResourceIdentifier.md)
 - [PlaylistsItemsResourceIdentifierMeta](docs/PlaylistsItemsResourceIdentifierMeta.md)
 - [PlaylistsMultiResourceDataDocument](docs/PlaylistsMultiResourceDataDocument.md)
 - [PlaylistsOwnerProfilesMultiRelationshipDataDocument](docs/PlaylistsOwnerProfilesMultiRelationshipDataDocument.md)
 - [PlaylistsOwnerProfilesMultiRelationshipObject](docs/PlaylistsOwnerProfilesMultiRelationshipObject.md)
 - [PlaylistsOwnersMultiRelationshipDataDocument](docs/PlaylistsOwnersMultiRelationshipDataDocument.md)
 - [PlaylistsOwnersMultiRelationshipObject](docs/PlaylistsOwnersMultiRelationshipObject.md)
 - [PlaylistsRelationships](docs/PlaylistsRelationships.md)
 - [PlaylistsResourceObject](docs/PlaylistsResourceObject.md)
 - [PlaylistsSingleResourceDataDocument](docs/PlaylistsSingleResourceDataDocument.md)
 - [PlaylistsSuggestedCoverArtsMultiRelationshipDataDocument](docs/PlaylistsSuggestedCoverArtsMultiRelationshipDataDocument.md)
 - [PlaylistsSuggestedCoverArtsMultiRelationshipObject](docs/PlaylistsSuggestedCoverArtsMultiRelationshipObject.md)
 - [PlaylistsSuggestedCoverArtsResourceIdentifier](docs/PlaylistsSuggestedCoverArtsResourceIdentifier.md)
 - [PlaylistsSuggestedCoverArtsResourceIdentifierMeta](docs/PlaylistsSuggestedCoverArtsResourceIdentifierMeta.md)
 - [PlaylistsUpdateOperationPayload](docs/PlaylistsUpdateOperationPayload.md)
 - [PlaylistsUpdateOperationPayloadData](docs/PlaylistsUpdateOperationPayloadData.md)
 - [PlaylistsUpdateOperationPayloadDataAttributes](docs/PlaylistsUpdateOperationPayloadDataAttributes.md)
 - [PlaylistsUpdateSingleResourceDataDocument](docs/PlaylistsUpdateSingleResourceDataDocument.md)
 - [PriceBilling](docs/PriceBilling.md)
 - [PriceConfigurationsAttributes](docs/PriceConfigurationsAttributes.md)
 - [PriceConfigurationsCreateOperationPayload](docs/PriceConfigurationsCreateOperationPayload.md)
 - [PriceConfigurationsCreateOperationPayloadData](docs/PriceConfigurationsCreateOperationPayloadData.md)
 - [PriceConfigurationsCreateOperationPayloadDataAttributes](docs/PriceConfigurationsCreateOperationPayloadDataAttributes.md)
 - [PriceConfigurationsCreateOperationPayloadDataRelationships](docs/PriceConfigurationsCreateOperationPayloadDataRelationships.md)
 - [PriceConfigurationsCreateOperationPayloadDataRelationshipsSubjects](docs/PriceConfigurationsCreateOperationPayloadDataRelationshipsSubjects.md)
 - [PriceConfigurationsCreateOperationPayloadSubjects](docs/PriceConfigurationsCreateOperationPayloadSubjects.md)
 - [PriceConfigurationsCreateResource400ResponseBody](docs/PriceConfigurationsCreateResource400ResponseBody.md)
 - [PriceConfigurationsCreateResource400ResponseBodyErrorsInner](docs/PriceConfigurationsCreateResource400ResponseBodyErrorsInner.md)
 - [PriceConfigurationsCreateResource403ResponseBody](docs/PriceConfigurationsCreateResource403ResponseBody.md)
 - [PriceConfigurationsCreateResource403ResponseBodyErrorsInner](docs/PriceConfigurationsCreateResource403ResponseBodyErrorsInner.md)
 - [PriceConfigurationsCreateSingleResourceDataDocument](docs/PriceConfigurationsCreateSingleResourceDataDocument.md)
 - [PriceConfigurationsMultiResourceDataDocument](docs/PriceConfigurationsMultiResourceDataDocument.md)
 - [PriceConfigurationsReadByFilter400ResponseBody](docs/PriceConfigurationsReadByFilter400ResponseBody.md)
 - [PriceConfigurationsReadById400ResponseBody](docs/PriceConfigurationsReadById400ResponseBody.md)
 - [PriceConfigurationsResourceObject](docs/PriceConfigurationsResourceObject.md)
 - [PriceConfigurationsSingleResourceDataDocument](docs/PriceConfigurationsSingleResourceDataDocument.md)
 - [ProviderOwnersAttributes](docs/ProviderOwnersAttributes.md)
 - [ProviderOwnersMultiResourceDataDocument](docs/ProviderOwnersMultiResourceDataDocument.md)
 - [ProviderOwnersOwnersMultiRelationshipDataDocument](docs/ProviderOwnersOwnersMultiRelationshipDataDocument.md)
 - [ProviderOwnersOwnersMultiRelationshipObject](docs/ProviderOwnersOwnersMultiRelationshipObject.md)
 - [ProviderOwnersProviderSingleRelationshipDataDocument](docs/ProviderOwnersProviderSingleRelationshipDataDocument.md)
 - [ProviderOwnersProviderSingleRelationshipObject](docs/ProviderOwnersProviderSingleRelationshipObject.md)
 - [ProviderOwnersRelationships](docs/ProviderOwnersRelationships.md)
 - [ProviderOwnersResourceObject](docs/ProviderOwnersResourceObject.md)
 - [ProviderProductInfosAttributes](docs/ProviderProductInfosAttributes.md)
 - [ProviderProductInfosMultiResourceDataDocument](docs/ProviderProductInfosMultiResourceDataDocument.md)
 - [ProviderProductInfosProviderSingleRelationshipDataDocument](docs/ProviderProductInfosProviderSingleRelationshipDataDocument.md)
 - [ProviderProductInfosProviderSingleRelationshipObject](docs/ProviderProductInfosProviderSingleRelationshipObject.md)
 - [ProviderProductInfosRelationships](docs/ProviderProductInfosRelationships.md)
 - [ProviderProductInfosResourceObject](docs/ProviderProductInfosResourceObject.md)
 - [ProviderProductInfosSubjectResourceIdentifier](docs/ProviderProductInfosSubjectResourceIdentifier.md)
 - [ProviderProductInfosSubjectResourceIdentifierMeta](docs/ProviderProductInfosSubjectResourceIdentifierMeta.md)
 - [ProviderProductInfosSubjectSingleRelationshipDataDocument](docs/ProviderProductInfosSubjectSingleRelationshipDataDocument.md)
 - [ProviderProductInfosSubjectSingleRelationshipObject](docs/ProviderProductInfosSubjectSingleRelationshipObject.md)
 - [ProvidersAttributes](docs/ProvidersAttributes.md)
 - [ProvidersResourceObject](docs/ProvidersResourceObject.md)
 - [ProvidersSingleResourceDataDocument](docs/ProvidersSingleResourceDataDocument.md)
 - [PurchasesAttributes](docs/PurchasesAttributes.md)
 - [PurchasesMultiResourceDataDocument](docs/PurchasesMultiResourceDataDocument.md)
 - [PurchasesOwnersMultiRelationshipDataDocument](docs/PurchasesOwnersMultiRelationshipDataDocument.md)
 - [PurchasesOwnersMultiRelationshipObject](docs/PurchasesOwnersMultiRelationshipObject.md)
 - [PurchasesRelationships](docs/PurchasesRelationships.md)
 - [PurchasesResourceObject](docs/PurchasesResourceObject.md)
 - [PurchasesSubjectResourceIdentifier](docs/PurchasesSubjectResourceIdentifier.md)
 - [PurchasesSubjectResourceIdentifierMeta](docs/PurchasesSubjectResourceIdentifierMeta.md)
 - [PurchasesSubjectSingleRelationshipDataDocument](docs/PurchasesSubjectSingleRelationshipDataDocument.md)
 - [PurchasesSubjectSingleRelationshipObject](docs/PurchasesSubjectSingleRelationshipObject.md)
 - [ReactionSummariesAttributes](docs/ReactionSummariesAttributes.md)
 - [ReactionSummariesMultiResourceDataDocument](docs/ReactionSummariesMultiResourceDataDocument.md)
 - [ReactionSummariesRelationships](docs/ReactionSummariesRelationships.md)
 - [ReactionSummariesResourceObject](docs/ReactionSummariesResourceObject.md)
 - [ReactionSummariesSubjectSingleRelationshipDataDocument](docs/ReactionSummariesSubjectSingleRelationshipDataDocument.md)
 - [ReactionSummariesSubjectSingleRelationshipObject](docs/ReactionSummariesSubjectSingleRelationshipObject.md)
 - [ReactionsAttributes](docs/ReactionsAttributes.md)
 - [ReactionsAuthorSingleRelationshipDataDocument](docs/ReactionsAuthorSingleRelationshipDataDocument.md)
 - [ReactionsAuthorSingleRelationshipObject](docs/ReactionsAuthorSingleRelationshipObject.md)
 - [ReactionsCreateOperationPayload](docs/ReactionsCreateOperationPayload.md)
 - [ReactionsCreateOperationPayloadData](docs/ReactionsCreateOperationPayloadData.md)
 - [ReactionsCreateOperationPayloadDataAttributes](docs/ReactionsCreateOperationPayloadDataAttributes.md)
 - [ReactionsCreateOperationPayloadDataRelationships](docs/ReactionsCreateOperationPayloadDataRelationships.md)
 - [ReactionsCreateOperationPayloadDataRelationshipsSubject](docs/ReactionsCreateOperationPayloadDataRelationshipsSubject.md)
 - [ReactionsCreateOperationPayloadDataRelationshipsSubjectData](docs/ReactionsCreateOperationPayloadDataRelationshipsSubjectData.md)
 - [ReactionsCreateSingleResourceDataDocument](docs/ReactionsCreateSingleResourceDataDocument.md)
 - [ReactionsMultiResourceDataDocument](docs/ReactionsMultiResourceDataDocument.md)
 - [ReactionsOwnersMultiRelationshipDataDocument](docs/ReactionsOwnersMultiRelationshipDataDocument.md)
 - [ReactionsOwnersMultiRelationshipObject](docs/ReactionsOwnersMultiRelationshipObject.md)
 - [ReactionsRelationships](docs/ReactionsRelationships.md)
 - [ReactionsResourceObject](docs/ReactionsResourceObject.md)
 - [ReactionsSubjectSingleRelationshipDataDocument](docs/ReactionsSubjectSingleRelationshipDataDocument.md)
 - [ReactionsSubjectSingleRelationshipObject](docs/ReactionsSubjectSingleRelationshipObject.md)
 - [RecurringPriceBilling](docs/RecurringPriceBilling.md)
 - [ReplacementOriginalIdentifier](docs/ReplacementOriginalIdentifier.md)
 - [ReplacementProvenance](docs/ReplacementProvenance.md)
 - [ResourceGrantInvitationsAttributes](docs/ResourceGrantInvitationsAttributes.md)
 - [ResourceGrantInvitationsCreateOperationPayload](docs/ResourceGrantInvitationsCreateOperationPayload.md)
 - [ResourceGrantInvitationsCreateOperationPayloadData](docs/ResourceGrantInvitationsCreateOperationPayloadData.md)
 - [ResourceGrantInvitationsCreateOperationPayloadDataAttributes](docs/ResourceGrantInvitationsCreateOperationPayloadDataAttributes.md)
 - [ResourceGrantInvitationsCreateOperationPayloadDataRelationships](docs/ResourceGrantInvitationsCreateOperationPayloadDataRelationships.md)
 - [ResourceGrantInvitationsCreateOperationPayloadDataRelationshipsSubject](docs/ResourceGrantInvitationsCreateOperationPayloadDataRelationshipsSubject.md)
 - [ResourceGrantInvitationsCreateOperationPayloadDataRelationshipsSubjectData](docs/ResourceGrantInvitationsCreateOperationPayloadDataRelationshipsSubjectData.md)
 - [ResourceGrantInvitationsCreateResource400ResponseBody](docs/ResourceGrantInvitationsCreateResource400ResponseBody.md)
 - [ResourceGrantInvitationsCreateResource403ResponseBody](docs/ResourceGrantInvitationsCreateResource403ResponseBody.md)
 - [ResourceGrantInvitationsCreateResource503ResponseBody](docs/ResourceGrantInvitationsCreateResource503ResponseBody.md)
 - [ResourceGrantInvitationsCreateResource503ResponseBodyErrorsInner](docs/ResourceGrantInvitationsCreateResource503ResponseBodyErrorsInner.md)
 - [ResourceGrantInvitationsCreateSingleResourceDataDocument](docs/ResourceGrantInvitationsCreateSingleResourceDataDocument.md)
 - [ResourceGrantInvitationsDeleteResource503ResponseBody](docs/ResourceGrantInvitationsDeleteResource503ResponseBody.md)
 - [ResourceGrantInvitationsMultiResourceDataDocument](docs/ResourceGrantInvitationsMultiResourceDataDocument.md)
 - [ResourceGrantInvitationsOwnersMultiRelationshipDataDocument](docs/ResourceGrantInvitationsOwnersMultiRelationshipDataDocument.md)
 - [ResourceGrantInvitationsOwnersMultiRelationshipObject](docs/ResourceGrantInvitationsOwnersMultiRelationshipObject.md)
 - [ResourceGrantInvitationsPreviewGrantSingleRelationshipDataDocument](docs/ResourceGrantInvitationsPreviewGrantSingleRelationshipDataDocument.md)
 - [ResourceGrantInvitationsPreviewGrantSingleRelationshipObject](docs/ResourceGrantInvitationsPreviewGrantSingleRelationshipObject.md)
 - [ResourceGrantInvitationsRelationships](docs/ResourceGrantInvitationsRelationships.md)
 - [ResourceGrantInvitationsResourceObject](docs/ResourceGrantInvitationsResourceObject.md)
 - [ResourceGrantInvitationsSingleResourceDataDocument](docs/ResourceGrantInvitationsSingleResourceDataDocument.md)
 - [ResourceGrantInvitationsSubjectResourceIdentifier](docs/ResourceGrantInvitationsSubjectResourceIdentifier.md)
 - [ResourceGrantInvitationsSubjectResourceIdentifierMeta](docs/ResourceGrantInvitationsSubjectResourceIdentifierMeta.md)
 - [ResourceGrantInvitationsSubjectSingleRelationshipDataDocument](docs/ResourceGrantInvitationsSubjectSingleRelationshipDataDocument.md)
 - [ResourceGrantInvitationsSubjectSingleRelationshipObject](docs/ResourceGrantInvitationsSubjectSingleRelationshipObject.md)
 - [ResourceGrantsAttributes](docs/ResourceGrantsAttributes.md)
 - [ResourceGrantsCreateOperationPayload](docs/ResourceGrantsCreateOperationPayload.md)
 - [ResourceGrantsCreateOperationPayloadData](docs/ResourceGrantsCreateOperationPayloadData.md)
 - [ResourceGrantsCreateOperationPayloadDataAttributes](docs/ResourceGrantsCreateOperationPayloadDataAttributes.md)
 - [ResourceGrantsCreateOperationPayloadDataRelationships](docs/ResourceGrantsCreateOperationPayloadDataRelationships.md)
 - [ResourceGrantsCreateOperationPayloadMeta](docs/ResourceGrantsCreateOperationPayloadMeta.md)
 - [ResourceGrantsCreateResource400ResponseBody](docs/ResourceGrantsCreateResource400ResponseBody.md)
 - [ResourceGrantsCreateResource400ResponseBodyErrorsInner](docs/ResourceGrantsCreateResource400ResponseBodyErrorsInner.md)
 - [ResourceGrantsCreateResource403ResponseBody](docs/ResourceGrantsCreateResource403ResponseBody.md)
 - [ResourceGrantsCreateResource403ResponseBodyErrorsInner](docs/ResourceGrantsCreateResource403ResponseBodyErrorsInner.md)
 - [ResourceGrantsCreateResource409ResponseBody](docs/ResourceGrantsCreateResource409ResponseBody.md)
 - [ResourceGrantsCreateResource429ResponseBody](docs/ResourceGrantsCreateResource429ResponseBody.md)
 - [ResourceGrantsCreateResource429ResponseBodyErrorsInner](docs/ResourceGrantsCreateResource429ResponseBodyErrorsInner.md)
 - [ResourceGrantsCreateResource503ResponseBody](docs/ResourceGrantsCreateResource503ResponseBody.md)
 - [ResourceGrantsCreateSingleResourceDataDocument](docs/ResourceGrantsCreateSingleResourceDataDocument.md)
 - [ResourceGrantsDeleteResource503ResponseBody](docs/ResourceGrantsDeleteResource503ResponseBody.md)
 - [ResourceGrantsGrantee](docs/ResourceGrantsGrantee.md)
 - [ResourceGrantsGranteeLinkage](docs/ResourceGrantsGranteeLinkage.md)
 - [ResourceGrantsGranteeSingleRelationshipDataDocument](docs/ResourceGrantsGranteeSingleRelationshipDataDocument.md)
 - [ResourceGrantsGranteeSingleRelationshipObject](docs/ResourceGrantsGranteeSingleRelationshipObject.md)
 - [ResourceGrantsInvitation](docs/ResourceGrantsInvitation.md)
 - [ResourceGrantsInvitationLinkage](docs/ResourceGrantsInvitationLinkage.md)
 - [ResourceGrantsInvitationSingleRelationshipDataDocument](docs/ResourceGrantsInvitationSingleRelationshipDataDocument.md)
 - [ResourceGrantsInvitationSingleRelationshipObject](docs/ResourceGrantsInvitationSingleRelationshipObject.md)
 - [ResourceGrantsMultiResourceDataDocument](docs/ResourceGrantsMultiResourceDataDocument.md)
 - [ResourceGrantsRelationships](docs/ResourceGrantsRelationships.md)
 - [ResourceGrantsResourceObject](docs/ResourceGrantsResourceObject.md)
 - [ResourceGrantsSingleResourceDataDocument](docs/ResourceGrantsSingleResourceDataDocument.md)
 - [ResourceGrantsSubject](docs/ResourceGrantsSubject.md)
 - [ResourceGrantsSubjectLinkage](docs/ResourceGrantsSubjectLinkage.md)
 - [ResourceGrantsSubjectResourceIdentifier](docs/ResourceGrantsSubjectResourceIdentifier.md)
 - [ResourceGrantsSubjectResourceIdentifierMeta](docs/ResourceGrantsSubjectResourceIdentifierMeta.md)
 - [ResourceGrantsSubjectSingleRelationshipDataDocument](docs/ResourceGrantsSubjectSingleRelationshipDataDocument.md)
 - [ResourceGrantsSubjectSingleRelationshipObject](docs/ResourceGrantsSubjectSingleRelationshipObject.md)
 - [ResourceGrantsUpdateOperationPayload](docs/ResourceGrantsUpdateOperationPayload.md)
 - [ResourceGrantsUpdateOperationPayloadData](docs/ResourceGrantsUpdateOperationPayloadData.md)
 - [ResourceGrantsUpdateOperationPayloadDataAttributes](docs/ResourceGrantsUpdateOperationPayloadDataAttributes.md)
 - [ResourceGrantsUpdateResource400ResponseBody](docs/ResourceGrantsUpdateResource400ResponseBody.md)
 - [ResourceGrantsUpdateResource400ResponseBodyErrorsInner](docs/ResourceGrantsUpdateResource400ResponseBodyErrorsInner.md)
 - [ResourceGrantsUpdateResource503ResponseBody](docs/ResourceGrantsUpdateResource503ResponseBody.md)
 - [ResourceGrantsUpdateSingleResourceDataDocument](docs/ResourceGrantsUpdateSingleResourceDataDocument.md)
 - [ResourceIdentifier](docs/ResourceIdentifier.md)
 - [ResourceObjectObjectObject](docs/ResourceObjectObjectObject.md)
 - [SavedSharesAttributes](docs/SavedSharesAttributes.md)
 - [SavedSharesCreateOperationPayload](docs/SavedSharesCreateOperationPayload.md)
 - [SavedSharesCreateOperationPayloadData](docs/SavedSharesCreateOperationPayloadData.md)
 - [SavedSharesCreateOperationPayloadDataRelationships](docs/SavedSharesCreateOperationPayloadDataRelationships.md)
 - [SavedSharesCreateOperationPayloadDataRelationshipsShare](docs/SavedSharesCreateOperationPayloadDataRelationshipsShare.md)
 - [SavedSharesCreateOperationPayloadDataRelationshipsShareData](docs/SavedSharesCreateOperationPayloadDataRelationshipsShareData.md)
 - [SavedSharesCreateOperationPayloadMeta](docs/SavedSharesCreateOperationPayloadMeta.md)
 - [SavedSharesCreateResource403ResponseBody](docs/SavedSharesCreateResource403ResponseBody.md)
 - [SavedSharesCreateResource403ResponseBodyErrorsInner](docs/SavedSharesCreateResource403ResponseBodyErrorsInner.md)
 - [SavedSharesCreateResource429ResponseBody](docs/SavedSharesCreateResource429ResponseBody.md)
 - [SavedSharesCreateResource503ResponseBody](docs/SavedSharesCreateResource503ResponseBody.md)
 - [SavedSharesCreateSingleResourceDataDocument](docs/SavedSharesCreateSingleResourceDataDocument.md)
 - [SavedSharesResourceObject](docs/SavedSharesResourceObject.md)
 - [ScopesAttributes](docs/ScopesAttributes.md)
 - [ScopesMultiResourceDataDocument](docs/ScopesMultiResourceDataDocument.md)
 - [ScopesResourceObject](docs/ScopesResourceObject.md)
 - [SearchHistoryEntriesAttributes](docs/SearchHistoryEntriesAttributes.md)
 - [SearchHistoryEntriesResourceObject](docs/SearchHistoryEntriesResourceObject.md)
 - [SearchResultsAlbumsMultiRelationshipDataDocument](docs/SearchResultsAlbumsMultiRelationshipDataDocument.md)
 - [SearchResultsAlbumsMultiRelationshipObject](docs/SearchResultsAlbumsMultiRelationshipObject.md)
 - [SearchResultsAlbumsResourceIdentifier](docs/SearchResultsAlbumsResourceIdentifier.md)
 - [SearchResultsAlbumsResourceIdentifierMeta](docs/SearchResultsAlbumsResourceIdentifierMeta.md)
 - [SearchResultsArtistsMultiRelationshipDataDocument](docs/SearchResultsArtistsMultiRelationshipDataDocument.md)
 - [SearchResultsArtistsMultiRelationshipObject](docs/SearchResultsArtistsMultiRelationshipObject.md)
 - [SearchResultsAttributes](docs/SearchResultsAttributes.md)
 - [SearchResultsMultiResourceDataDocument](docs/SearchResultsMultiResourceDataDocument.md)
 - [SearchResultsPlaylistsMultiRelationshipDataDocument](docs/SearchResultsPlaylistsMultiRelationshipDataDocument.md)
 - [SearchResultsPlaylistsMultiRelationshipObject](docs/SearchResultsPlaylistsMultiRelationshipObject.md)
 - [SearchResultsRelationships](docs/SearchResultsRelationships.md)
 - [SearchResultsResourceObject](docs/SearchResultsResourceObject.md)
 - [SearchResultsTopHitsMultiRelationshipDataDocument](docs/SearchResultsTopHitsMultiRelationshipDataDocument.md)
 - [SearchResultsTopHitsMultiRelationshipObject](docs/SearchResultsTopHitsMultiRelationshipObject.md)
 - [SearchResultsTopHitsResourceIdentifier](docs/SearchResultsTopHitsResourceIdentifier.md)
 - [SearchResultsTopHitsResourceIdentifierMeta](docs/SearchResultsTopHitsResourceIdentifierMeta.md)
 - [SearchResultsTracksMultiRelationshipDataDocument](docs/SearchResultsTracksMultiRelationshipDataDocument.md)
 - [SearchResultsTracksMultiRelationshipObject](docs/SearchResultsTracksMultiRelationshipObject.md)
 - [SearchResultsTracksResourceIdentifier](docs/SearchResultsTracksResourceIdentifier.md)
 - [SearchResultsTracksResourceIdentifierMeta](docs/SearchResultsTracksResourceIdentifierMeta.md)
 - [SearchResultsVideosMultiRelationshipDataDocument](docs/SearchResultsVideosMultiRelationshipDataDocument.md)
 - [SearchResultsVideosMultiRelationshipObject](docs/SearchResultsVideosMultiRelationshipObject.md)
 - [SearchResultsVideosResourceIdentifier](docs/SearchResultsVideosResourceIdentifier.md)
 - [SearchResultsVideosResourceIdentifierMeta](docs/SearchResultsVideosResourceIdentifierMeta.md)
 - [SearchSuggestionsAttributes](docs/SearchSuggestionsAttributes.md)
 - [SearchSuggestionsDirectHitsMultiRelationshipDataDocument](docs/SearchSuggestionsDirectHitsMultiRelationshipDataDocument.md)
 - [SearchSuggestionsDirectHitsMultiRelationshipObject](docs/SearchSuggestionsDirectHitsMultiRelationshipObject.md)
 - [SearchSuggestionsDirectHitsResourceIdentifier](docs/SearchSuggestionsDirectHitsResourceIdentifier.md)
 - [SearchSuggestionsDirectHitsResourceIdentifierMeta](docs/SearchSuggestionsDirectHitsResourceIdentifierMeta.md)
 - [SearchSuggestionsHighlights](docs/SearchSuggestionsHighlights.md)
 - [SearchSuggestionsHistoryMultiRelationshipDataDocument](docs/SearchSuggestionsHistoryMultiRelationshipDataDocument.md)
 - [SearchSuggestionsHistoryMultiRelationshipObject](docs/SearchSuggestionsHistoryMultiRelationshipObject.md)
 - [SearchSuggestionsMultiResourceDataDocument](docs/SearchSuggestionsMultiResourceDataDocument.md)
 - [SearchSuggestionsRelationships](docs/SearchSuggestionsRelationships.md)
 - [SearchSuggestionsResourceObject](docs/SearchSuggestionsResourceObject.md)
 - [SearchSuggestionsSuggestions](docs/SearchSuggestionsSuggestions.md)
 - [SharesAttributes](docs/SharesAttributes.md)
 - [SharesCreateOperationPayload](docs/SharesCreateOperationPayload.md)
 - [SharesCreateOperationPayloadData](docs/SharesCreateOperationPayloadData.md)
 - [SharesCreateOperationPayloadDataAttributes](docs/SharesCreateOperationPayloadDataAttributes.md)
 - [SharesCreateOperationPayloadDataRelationships](docs/SharesCreateOperationPayloadDataRelationships.md)
 - [SharesCreateOperationPayloadDataRelationshipsSharedResources](docs/SharesCreateOperationPayloadDataRelationshipsSharedResources.md)
 - [SharesCreateOperationPayloadDataRelationshipsSharedResourcesData](docs/SharesCreateOperationPayloadDataRelationshipsSharedResourcesData.md)
 - [SharesCreateResource400ResponseBody](docs/SharesCreateResource400ResponseBody.md)
 - [SharesCreateResource403ResponseBody](docs/SharesCreateResource403ResponseBody.md)
 - [SharesCreateResource503ResponseBody](docs/SharesCreateResource503ResponseBody.md)
 - [SharesCreateSingleResourceDataDocument](docs/SharesCreateSingleResourceDataDocument.md)
 - [SharesDeleteResource503ResponseBody](docs/SharesDeleteResource503ResponseBody.md)
 - [SharesMultiResourceDataDocument](docs/SharesMultiResourceDataDocument.md)
 - [SharesOwnersMultiRelationshipDataDocument](docs/SharesOwnersMultiRelationshipDataDocument.md)
 - [SharesOwnersMultiRelationshipObject](docs/SharesOwnersMultiRelationshipObject.md)
 - [SharesRelationships](docs/SharesRelationships.md)
 - [SharesResourceObject](docs/SharesResourceObject.md)
 - [SharesSharedResourcesMultiRelationshipDataDocument](docs/SharesSharedResourcesMultiRelationshipDataDocument.md)
 - [SharesSharedResourcesMultiRelationshipObject](docs/SharesSharedResourcesMultiRelationshipObject.md)
 - [SharesSharedResourcesResourceIdentifier](docs/SharesSharedResourcesResourceIdentifier.md)
 - [SharesSharedResourcesResourceIdentifierMeta](docs/SharesSharedResourcesResourceIdentifierMeta.md)
 - [SharesSingleResourceDataDocument](docs/SharesSingleResourceDataDocument.md)
 - [SharesUpdateOperationPayload](docs/SharesUpdateOperationPayload.md)
 - [SharesUpdateOperationPayloadData](docs/SharesUpdateOperationPayloadData.md)
 - [SharesUpdateOperationPayloadDataAttributes](docs/SharesUpdateOperationPayloadDataAttributes.md)
 - [SharesUpdateResource503ResponseBody](docs/SharesUpdateResource503ResponseBody.md)
 - [SharesUpdateSingleResourceDataDocument](docs/SharesUpdateSingleResourceDataDocument.md)
 - [SharingSummariesAttributes](docs/SharingSummariesAttributes.md)
 - [SharingSummariesMultiResourceDataDocument](docs/SharingSummariesMultiResourceDataDocument.md)
 - [SharingSummariesRelationships](docs/SharingSummariesRelationships.md)
 - [SharingSummariesResourceObject](docs/SharingSummariesResourceObject.md)
 - [SharingSummariesSubjectResourceIdentifier](docs/SharingSummariesSubjectResourceIdentifier.md)
 - [SharingSummariesSubjectResourceIdentifierMeta](docs/SharingSummariesSubjectResourceIdentifierMeta.md)
 - [SharingSummariesSubjectSingleRelationshipDataDocument](docs/SharingSummariesSubjectSingleRelationshipDataDocument.md)
 - [SharingSummariesSubjectSingleRelationshipObject](docs/SharingSummariesSubjectSingleRelationshipObject.md)
 - [Site](docs/Site.md)
 - [SourceProcessing](docs/SourceProcessing.md)
 - [SquareConnectionsAttributes](docs/SquareConnectionsAttributes.md)
 - [SquareConnectionsCapability](docs/SquareConnectionsCapability.md)
 - [SquareConnectionsCreateOperationPayload](docs/SquareConnectionsCreateOperationPayload.md)
 - [SquareConnectionsCreateOperationPayloadData](docs/SquareConnectionsCreateOperationPayloadData.md)
 - [SquareConnectionsCreateOperationPayloadMeta](docs/SquareConnectionsCreateOperationPayloadMeta.md)
 - [SquareConnectionsCreateResource403ResponseBody](docs/SquareConnectionsCreateResource403ResponseBody.md)
 - [SquareConnectionsCreateSingleResourceDataDocument](docs/SquareConnectionsCreateSingleResourceDataDocument.md)
 - [SquareConnectionsReadById403ResponseBody](docs/SquareConnectionsReadById403ResponseBody.md)
 - [SquareConnectionsRelationships](docs/SquareConnectionsRelationships.md)
 - [SquareConnectionsResourceObject](docs/SquareConnectionsResourceObject.md)
 - [SquareConnectionsSelectedSiteReadSingleDataRelationship403ResponseBody](docs/SquareConnectionsSelectedSiteReadSingleDataRelationship403ResponseBody.md)
 - [SquareConnectionsSelectedSiteRelationshipUpdateOperationPayload](docs/SquareConnectionsSelectedSiteRelationshipUpdateOperationPayload.md)
 - [SquareConnectionsSelectedSiteRelationshipUpdateOperationPayloadData](docs/SquareConnectionsSelectedSiteRelationshipUpdateOperationPayloadData.md)
 - [SquareConnectionsSelectedSiteSingleRelationshipDataDocument](docs/SquareConnectionsSelectedSiteSingleRelationshipDataDocument.md)
 - [SquareConnectionsSelectedSiteSingleRelationshipObject](docs/SquareConnectionsSelectedSiteSingleRelationshipObject.md)
 - [SquareConnectionsSelectedSiteUpdateResourceIdentifier](docs/SquareConnectionsSelectedSiteUpdateResourceIdentifier.md)
 - [SquareConnectionsSelectedSiteUpdateSingleDataRelationship403ResponseBody](docs/SquareConnectionsSelectedSiteUpdateSingleDataRelationship403ResponseBody.md)
 - [SquareConnectionsSelectedSiteUpdateSingleDataRelationship409ResponseBody](docs/SquareConnectionsSelectedSiteUpdateSingleDataRelationship409ResponseBody.md)
 - [SquareConnectionsSelectedSiteUpdateSingleDataRelationship409ResponseBodyErrorsInner](docs/SquareConnectionsSelectedSiteUpdateSingleDataRelationship409ResponseBodyErrorsInner.md)
 - [SquareConnectionsSelectedSiteUpdateSingleRelationshipDataDocument](docs/SquareConnectionsSelectedSiteUpdateSingleRelationshipDataDocument.md)
 - [SquareConnectionsSingleResourceDataDocument](docs/SquareConnectionsSingleResourceDataDocument.md)
 - [SquareConnectionsSitesMultiRelationshipDataDocument](docs/SquareConnectionsSitesMultiRelationshipDataDocument.md)
 - [SquareConnectionsSitesMultiRelationshipObject](docs/SquareConnectionsSitesMultiRelationshipObject.md)
 - [SquareConnectionsSitesReadMultiDataRelationship403ResponseBody](docs/SquareConnectionsSitesReadMultiDataRelationship403ResponseBody.md)
 - [SquareItemVariationPhysicalCountsAttributes](docs/SquareItemVariationPhysicalCountsAttributes.md)
 - [SquareItemVariationPhysicalCountsCreateOperationPayload](docs/SquareItemVariationPhysicalCountsCreateOperationPayload.md)
 - [SquareItemVariationPhysicalCountsCreateOperationPayloadData](docs/SquareItemVariationPhysicalCountsCreateOperationPayloadData.md)
 - [SquareItemVariationPhysicalCountsCreateOperationPayloadDataAttributes](docs/SquareItemVariationPhysicalCountsCreateOperationPayloadDataAttributes.md)
 - [SquareItemVariationPhysicalCountsCreateOperationPayloadDataRelationships](docs/SquareItemVariationPhysicalCountsCreateOperationPayloadDataRelationships.md)
 - [SquareItemVariationPhysicalCountsCreateOperationPayloadDataRelationshipsVariations](docs/SquareItemVariationPhysicalCountsCreateOperationPayloadDataRelationshipsVariations.md)
 - [SquareItemVariationPhysicalCountsCreateResource403ResponseBody](docs/SquareItemVariationPhysicalCountsCreateResource403ResponseBody.md)
 - [SquareItemVariationPhysicalCountsCreateResource409ResponseBody](docs/SquareItemVariationPhysicalCountsCreateResource409ResponseBody.md)
 - [SquareItemVariationPhysicalCountsCreateResource409ResponseBodyErrorsInner](docs/SquareItemVariationPhysicalCountsCreateResource409ResponseBodyErrorsInner.md)
 - [SquareItemVariationPhysicalCountsCreateSingleResourceDataDocument](docs/SquareItemVariationPhysicalCountsCreateSingleResourceDataDocument.md)
 - [SquareItemVariationPhysicalCountsResourceObject](docs/SquareItemVariationPhysicalCountsResourceObject.md)
 - [SquareItemVariationsArtworksMultiRelationshipDataDocument](docs/SquareItemVariationsArtworksMultiRelationshipDataDocument.md)
 - [SquareItemVariationsArtworksMultiRelationshipDataDocumentMeta](docs/SquareItemVariationsArtworksMultiRelationshipDataDocumentMeta.md)
 - [SquareItemVariationsArtworksMultiRelationshipObject](docs/SquareItemVariationsArtworksMultiRelationshipObject.md)
 - [SquareItemVariationsArtworksReadMultiDataRelationship403ResponseBody](docs/SquareItemVariationsArtworksReadMultiDataRelationship403ResponseBody.md)
 - [SquareItemVariationsArtworksReadMultiDataRelationship409ResponseBody](docs/SquareItemVariationsArtworksReadMultiDataRelationship409ResponseBody.md)
 - [SquareItemVariationsArtworksReadMultiDataRelationship409ResponseBodyErrorsInner](docs/SquareItemVariationsArtworksReadMultiDataRelationship409ResponseBodyErrorsInner.md)
 - [SquareItemVariationsArtworksRelationshipUpdateOperationPayload](docs/SquareItemVariationsArtworksRelationshipUpdateOperationPayload.md)
 - [SquareItemVariationsArtworksRelationshipUpdateOperationPayloadMeta](docs/SquareItemVariationsArtworksRelationshipUpdateOperationPayloadMeta.md)
 - [SquareItemVariationsArtworksUpdateMultiDataRelationship403ResponseBody](docs/SquareItemVariationsArtworksUpdateMultiDataRelationship403ResponseBody.md)
 - [SquareItemVariationsArtworksUpdateMultiDataRelationship409ResponseBody](docs/SquareItemVariationsArtworksUpdateMultiDataRelationship409ResponseBody.md)
 - [SquareItemVariationsArtworksUpdateMultiDataRelationship409ResponseBodyErrorsInner](docs/SquareItemVariationsArtworksUpdateMultiDataRelationship409ResponseBodyErrorsInner.md)
 - [SquareItemVariationsArtworksUpdateMultiDataRelationship413ResponseBody](docs/SquareItemVariationsArtworksUpdateMultiDataRelationship413ResponseBody.md)
 - [SquareItemVariationsArtworksUpdateMultiDataRelationship413ResponseBodyErrorsInner](docs/SquareItemVariationsArtworksUpdateMultiDataRelationship413ResponseBodyErrorsInner.md)
 - [SquareItemVariationsArtworksUpdateMultiRelationshipDataDocument](docs/SquareItemVariationsArtworksUpdateMultiRelationshipDataDocument.md)
 - [SquareItemVariationsArtworksUpdateMultiRelationshipDataDocumentMeta](docs/SquareItemVariationsArtworksUpdateMultiRelationshipDataDocumentMeta.md)
 - [SquareItemVariationsArtworksUpdateResourceIdentifier](docs/SquareItemVariationsArtworksUpdateResourceIdentifier.md)
 - [SquareItemVariationsAttributes](docs/SquareItemVariationsAttributes.md)
 - [SquareItemVariationsCreateOperationPayload](docs/SquareItemVariationsCreateOperationPayload.md)
 - [SquareItemVariationsCreateOperationPayloadData](docs/SquareItemVariationsCreateOperationPayloadData.md)
 - [SquareItemVariationsCreateOperationPayloadDataAttributes](docs/SquareItemVariationsCreateOperationPayloadDataAttributes.md)
 - [SquareItemVariationsCreateOperationPayloadDataRelationships](docs/SquareItemVariationsCreateOperationPayloadDataRelationships.md)
 - [SquareItemVariationsCreateOperationPayloadDataRelationshipsItems](docs/SquareItemVariationsCreateOperationPayloadDataRelationshipsItems.md)
 - [SquareItemVariationsCreateOperationPayloadLocal](docs/SquareItemVariationsCreateOperationPayloadLocal.md)
 - [SquareItemVariationsCreateOperationPayloadLocalData](docs/SquareItemVariationsCreateOperationPayloadLocalData.md)
 - [SquareItemVariationsCreateOperationPayloadLocalDataRelationships](docs/SquareItemVariationsCreateOperationPayloadLocalDataRelationships.md)
 - [SquareItemVariationsCreateOperationPayloadLocalDataRelationshipsItems](docs/SquareItemVariationsCreateOperationPayloadLocalDataRelationshipsItems.md)
 - [SquareItemVariationsCreateOperationPayloadLocalItem](docs/SquareItemVariationsCreateOperationPayloadLocalItem.md)
 - [SquareItemVariationsCreateResource403ResponseBody](docs/SquareItemVariationsCreateResource403ResponseBody.md)
 - [SquareItemVariationsCreateResource409ResponseBody](docs/SquareItemVariationsCreateResource409ResponseBody.md)
 - [SquareItemVariationsCreateResource409ResponseBodyErrorsInner](docs/SquareItemVariationsCreateResource409ResponseBodyErrorsInner.md)
 - [SquareItemVariationsCreateSingleResourceDataDocument](docs/SquareItemVariationsCreateSingleResourceDataDocument.md)
 - [SquareItemVariationsCreateSingleResourceDataDocumentMeta](docs/SquareItemVariationsCreateSingleResourceDataDocumentMeta.md)
 - [SquareItemVariationsDeleteResource403ResponseBody](docs/SquareItemVariationsDeleteResource403ResponseBody.md)
 - [SquareItemVariationsDeleteResource409ResponseBody](docs/SquareItemVariationsDeleteResource409ResponseBody.md)
 - [SquareItemVariationsDeleteResource409ResponseBodyErrorsInner](docs/SquareItemVariationsDeleteResource409ResponseBodyErrorsInner.md)
 - [SquareItemVariationsExpectedItemRevision](docs/SquareItemVariationsExpectedItemRevision.md)
 - [SquareItemVariationsOwnersMultiRelationshipDataDocument](docs/SquareItemVariationsOwnersMultiRelationshipDataDocument.md)
 - [SquareItemVariationsOwnersMultiRelationshipObject](docs/SquareItemVariationsOwnersMultiRelationshipObject.md)
 - [SquareItemVariationsReadById403ResponseBody](docs/SquareItemVariationsReadById403ResponseBody.md)
 - [SquareItemVariationsReadById409ResponseBody](docs/SquareItemVariationsReadById409ResponseBody.md)
 - [SquareItemVariationsReadById409ResponseBodyErrorsInner](docs/SquareItemVariationsReadById409ResponseBodyErrorsInner.md)
 - [SquareItemVariationsRelationships](docs/SquareItemVariationsRelationships.md)
 - [SquareItemVariationsResourceObject](docs/SquareItemVariationsResourceObject.md)
 - [SquareItemVariationsSingleResourceDataDocument](docs/SquareItemVariationsSingleResourceDataDocument.md)
 - [SquareItemVariationsUpdateOperationPayload](docs/SquareItemVariationsUpdateOperationPayload.md)
 - [SquareItemVariationsUpdateOperationPayloadData](docs/SquareItemVariationsUpdateOperationPayloadData.md)
 - [SquareItemVariationsUpdateOperationPayloadDataAttributes](docs/SquareItemVariationsUpdateOperationPayloadDataAttributes.md)
 - [SquareItemVariationsUpdateOperationPayloadMeta](docs/SquareItemVariationsUpdateOperationPayloadMeta.md)
 - [SquareItemVariationsUpdateResource403ResponseBody](docs/SquareItemVariationsUpdateResource403ResponseBody.md)
 - [SquareItemVariationsUpdateResource409ResponseBody](docs/SquareItemVariationsUpdateResource409ResponseBody.md)
 - [SquareItemVariationsUpdateResource409ResponseBodyErrorsInner](docs/SquareItemVariationsUpdateResource409ResponseBodyErrorsInner.md)
 - [SquareItemVariationsUpdateSingleResourceDataDocument](docs/SquareItemVariationsUpdateSingleResourceDataDocument.md)
 - [SquareItemsArtworksMultiRelationshipDataDocument](docs/SquareItemsArtworksMultiRelationshipDataDocument.md)
 - [SquareItemsArtworksMultiRelationshipObject](docs/SquareItemsArtworksMultiRelationshipObject.md)
 - [SquareItemsArtworksReadMultiDataRelationship409ResponseBody](docs/SquareItemsArtworksReadMultiDataRelationship409ResponseBody.md)
 - [SquareItemsArtworksRelationshipUpdateOperationPayload](docs/SquareItemsArtworksRelationshipUpdateOperationPayload.md)
 - [SquareItemsArtworksRelationshipUpdateOperationPayloadMeta](docs/SquareItemsArtworksRelationshipUpdateOperationPayloadMeta.md)
 - [SquareItemsArtworksUpdateMultiDataRelationship403ResponseBody](docs/SquareItemsArtworksUpdateMultiDataRelationship403ResponseBody.md)
 - [SquareItemsArtworksUpdateMultiDataRelationship409ResponseBody](docs/SquareItemsArtworksUpdateMultiDataRelationship409ResponseBody.md)
 - [SquareItemsArtworksUpdateMultiDataRelationship409ResponseBodyErrorsInner](docs/SquareItemsArtworksUpdateMultiDataRelationship409ResponseBodyErrorsInner.md)
 - [SquareItemsArtworksUpdateMultiDataRelationship413ResponseBody](docs/SquareItemsArtworksUpdateMultiDataRelationship413ResponseBody.md)
 - [SquareItemsArtworksUpdateMultiRelationshipDataDocument](docs/SquareItemsArtworksUpdateMultiRelationshipDataDocument.md)
 - [SquareItemsArtworksUpdateMultiRelationshipDataDocumentMeta](docs/SquareItemsArtworksUpdateMultiRelationshipDataDocumentMeta.md)
 - [SquareItemsArtworksUpdateResourceIdentifier](docs/SquareItemsArtworksUpdateResourceIdentifier.md)
 - [SquareItemsAttributes](docs/SquareItemsAttributes.md)
 - [SquareItemsCreateOperationPayload](docs/SquareItemsCreateOperationPayload.md)
 - [SquareItemsCreateOperationPayloadData](docs/SquareItemsCreateOperationPayloadData.md)
 - [SquareItemsCreateOperationPayloadDataAttributes](docs/SquareItemsCreateOperationPayloadDataAttributes.md)
 - [SquareItemsCreateOperationPayloadDataRelationships](docs/SquareItemsCreateOperationPayloadDataRelationships.md)
 - [SquareItemsCreateOperationPayloadDataRelationshipsSites](docs/SquareItemsCreateOperationPayloadDataRelationshipsSites.md)
 - [SquareItemsDeleteResource403ResponseBody](docs/SquareItemsDeleteResource403ResponseBody.md)
 - [SquareItemsDeleteResource409ResponseBody](docs/SquareItemsDeleteResource409ResponseBody.md)
 - [SquareItemsDeleteResource409ResponseBodyErrorsInner](docs/SquareItemsDeleteResource409ResponseBodyErrorsInner.md)
 - [SquareItemsMultiResourceDataDocument](docs/SquareItemsMultiResourceDataDocument.md)
 - [SquareItemsOwnersMultiRelationshipDataDocument](docs/SquareItemsOwnersMultiRelationshipDataDocument.md)
 - [SquareItemsOwnersMultiRelationshipObject](docs/SquareItemsOwnersMultiRelationshipObject.md)
 - [SquareItemsReadByFilter403ResponseBody](docs/SquareItemsReadByFilter403ResponseBody.md)
 - [SquareItemsReadByFilter409ResponseBody](docs/SquareItemsReadByFilter409ResponseBody.md)
 - [SquareItemsReadById403ResponseBody](docs/SquareItemsReadById403ResponseBody.md)
 - [SquareItemsReadById409ResponseBody](docs/SquareItemsReadById409ResponseBody.md)
 - [SquareItemsRelationships](docs/SquareItemsRelationships.md)
 - [SquareItemsResourceObject](docs/SquareItemsResourceObject.md)
 - [SquareItemsSingleResourceDataDocument](docs/SquareItemsSingleResourceDataDocument.md)
 - [SquareItemsUpdateOperationPayload](docs/SquareItemsUpdateOperationPayload.md)
 - [SquareItemsUpdateOperationPayloadData](docs/SquareItemsUpdateOperationPayloadData.md)
 - [SquareItemsUpdateOperationPayloadDataAttributes](docs/SquareItemsUpdateOperationPayloadDataAttributes.md)
 - [SquareItemsUpdateOperationPayloadMeta](docs/SquareItemsUpdateOperationPayloadMeta.md)
 - [SquareItemsUpdateResource403ResponseBody](docs/SquareItemsUpdateResource403ResponseBody.md)
 - [SquareItemsUpdateResource409ResponseBody](docs/SquareItemsUpdateResource409ResponseBody.md)
 - [SquareItemsUpdateResource409ResponseBodyErrorsInner](docs/SquareItemsUpdateResource409ResponseBodyErrorsInner.md)
 - [SquareItemsUpdateSingleResourceDataDocument](docs/SquareItemsUpdateSingleResourceDataDocument.md)
 - [SquareItemsVariationsMultiRelationshipDataDocument](docs/SquareItemsVariationsMultiRelationshipDataDocument.md)
 - [SquareItemsVariationsMultiRelationshipObject](docs/SquareItemsVariationsMultiRelationshipObject.md)
 - [SquareItemsVariationsReadMultiDataRelationship403ResponseBody](docs/SquareItemsVariationsReadMultiDataRelationship403ResponseBody.md)
 - [SquareItemsVariationsReadMultiDataRelationship409ResponseBody](docs/SquareItemsVariationsReadMultiDataRelationship409ResponseBody.md)
 - [SquareItemsVariationsRelationshipUpdateOperationPayload](docs/SquareItemsVariationsRelationshipUpdateOperationPayload.md)
 - [SquareItemsVariationsRelationshipUpdateOperationPayloadMeta](docs/SquareItemsVariationsRelationshipUpdateOperationPayloadMeta.md)
 - [SquareItemsVariationsUpdateMultiDataRelationship403ResponseBody](docs/SquareItemsVariationsUpdateMultiDataRelationship403ResponseBody.md)
 - [SquareItemsVariationsUpdateMultiDataRelationship409ResponseBody](docs/SquareItemsVariationsUpdateMultiDataRelationship409ResponseBody.md)
 - [SquareItemsVariationsUpdateMultiRelationshipDataDocument](docs/SquareItemsVariationsUpdateMultiRelationshipDataDocument.md)
 - [SquareItemsVariationsUpdateMultiRelationshipDataDocumentMeta](docs/SquareItemsVariationsUpdateMultiRelationshipDataDocumentMeta.md)
 - [SquareItemsVariationsUpdateResourceIdentifier](docs/SquareItemsVariationsUpdateResourceIdentifier.md)
 - [SquareSitesAttributes](docs/SquareSitesAttributes.md)
 - [SquareSitesItemsAddMultiDataRelationship403ResponseBody](docs/SquareSitesItemsAddMultiDataRelationship403ResponseBody.md)
 - [SquareSitesItemsAddMultiDataRelationship409ResponseBody](docs/SquareSitesItemsAddMultiDataRelationship409ResponseBody.md)
 - [SquareSitesItemsMultiRelationshipDataDocument](docs/SquareSitesItemsMultiRelationshipDataDocument.md)
 - [SquareSitesItemsMultiRelationshipObject](docs/SquareSitesItemsMultiRelationshipObject.md)
 - [SquareSitesItemsReadMultiDataRelationship403ResponseBody](docs/SquareSitesItemsReadMultiDataRelationship403ResponseBody.md)
 - [SquareSitesItemsReadMultiDataRelationship409ResponseBody](docs/SquareSitesItemsReadMultiDataRelationship409ResponseBody.md)
 - [SquareSitesItemsReadMultiDataRelationship409ResponseBodyErrorsInner](docs/SquareSitesItemsReadMultiDataRelationship409ResponseBodyErrorsInner.md)
 - [SquareSitesItemsRelationshipAddOperationPayload](docs/SquareSitesItemsRelationshipAddOperationPayload.md)
 - [SquareSitesItemsRelationshipAddOperationPayloadData](docs/SquareSitesItemsRelationshipAddOperationPayloadData.md)
 - [SquareSitesItemsRelationshipRemoveOperationPayload](docs/SquareSitesItemsRelationshipRemoveOperationPayload.md)
 - [SquareSitesItemsRelationshipRemoveOperationPayloadData](docs/SquareSitesItemsRelationshipRemoveOperationPayloadData.md)
 - [SquareSitesItemsRemoveMultiDataRelationship403ResponseBody](docs/SquareSitesItemsRemoveMultiDataRelationship403ResponseBody.md)
 - [SquareSitesItemsRemoveMultiDataRelationship409ResponseBody](docs/SquareSitesItemsRemoveMultiDataRelationship409ResponseBody.md)
 - [SquareSitesRelationships](docs/SquareSitesRelationships.md)
 - [SquareSitesResourceObject](docs/SquareSitesResourceObject.md)
 - [StripeConnectionsAttributes](docs/StripeConnectionsAttributes.md)
 - [StripeConnectionsCreateOperationPayload](docs/StripeConnectionsCreateOperationPayload.md)
 - [StripeConnectionsCreateOperationPayloadData](docs/StripeConnectionsCreateOperationPayloadData.md)
 - [StripeConnectionsCreateOperationPayloadDataAttributes](docs/StripeConnectionsCreateOperationPayloadDataAttributes.md)
 - [StripeConnectionsCreateOperationPayloadMeta](docs/StripeConnectionsCreateOperationPayloadMeta.md)
 - [StripeConnectionsCreateSingleResourceDataDocument](docs/StripeConnectionsCreateSingleResourceDataDocument.md)
 - [StripeConnectionsMultiResourceDataDocument](docs/StripeConnectionsMultiResourceDataDocument.md)
 - [StripeConnectionsOwnersMultiRelationshipDataDocument](docs/StripeConnectionsOwnersMultiRelationshipDataDocument.md)
 - [StripeConnectionsOwnersMultiRelationshipObject](docs/StripeConnectionsOwnersMultiRelationshipObject.md)
 - [StripeConnectionsRelationships](docs/StripeConnectionsRelationships.md)
 - [StripeConnectionsResourceObject](docs/StripeConnectionsResourceObject.md)
 - [StripeDashboardLinksAttributes](docs/StripeDashboardLinksAttributes.md)
 - [StripeDashboardLinksMultiResourceDataDocument](docs/StripeDashboardLinksMultiResourceDataDocument.md)
 - [StripeDashboardLinksOwnersMultiRelationshipDataDocument](docs/StripeDashboardLinksOwnersMultiRelationshipDataDocument.md)
 - [StripeDashboardLinksOwnersMultiRelationshipObject](docs/StripeDashboardLinksOwnersMultiRelationshipObject.md)
 - [StripeDashboardLinksRelationships](docs/StripeDashboardLinksRelationships.md)
 - [StripeDashboardLinksResourceObject](docs/StripeDashboardLinksResourceObject.md)
 - [StudioHomeEventTilesAttributes](docs/StudioHomeEventTilesAttributes.md)
 - [StudioHomeEventTilesResourceObject](docs/StudioHomeEventTilesResourceObject.md)
 - [StudioHomeEventTilesSingleResourceDataDocument](docs/StudioHomeEventTilesSingleResourceDataDocument.md)
 - [StudioHomeInsightTilesAttributes](docs/StudioHomeInsightTilesAttributes.md)
 - [StudioHomeInsightTilesItemsMultiRelationshipDataDocument](docs/StudioHomeInsightTilesItemsMultiRelationshipDataDocument.md)
 - [StudioHomeInsightTilesItemsMultiRelationshipObject](docs/StudioHomeInsightTilesItemsMultiRelationshipObject.md)
 - [StudioHomeInsightTilesRelationships](docs/StudioHomeInsightTilesRelationships.md)
 - [StudioHomeInsightTilesResourceObject](docs/StudioHomeInsightTilesResourceObject.md)
 - [StudioHomeInsightTilesSingleResourceDataDocument](docs/StudioHomeInsightTilesSingleResourceDataDocument.md)
 - [StudioHomeMerchTilesAttributes](docs/StudioHomeMerchTilesAttributes.md)
 - [StudioHomeMerchTilesItemsMultiRelationshipDataDocument](docs/StudioHomeMerchTilesItemsMultiRelationshipDataDocument.md)
 - [StudioHomeMerchTilesItemsMultiRelationshipObject](docs/StudioHomeMerchTilesItemsMultiRelationshipObject.md)
 - [StudioHomeMerchTilesRelationships](docs/StudioHomeMerchTilesRelationships.md)
 - [StudioHomeMerchTilesResourceObject](docs/StudioHomeMerchTilesResourceObject.md)
 - [StudioHomeMerchTilesSingleResourceDataDocument](docs/StudioHomeMerchTilesSingleResourceDataDocument.md)
 - [StudioHomeMerchTilesSquareConnectionSingleRelationshipDataDocument](docs/StudioHomeMerchTilesSquareConnectionSingleRelationshipDataDocument.md)
 - [StudioHomeMerchTilesSquareConnectionSingleRelationshipObject](docs/StudioHomeMerchTilesSquareConnectionSingleRelationshipObject.md)
 - [StudioHomeMusicTilesAttributes](docs/StudioHomeMusicTilesAttributes.md)
 - [StudioHomeMusicTilesAttributesContentCounts](docs/StudioHomeMusicTilesAttributesContentCounts.md)
 - [StudioHomeMusicTilesItemsMultiRelationshipDataDocument](docs/StudioHomeMusicTilesItemsMultiRelationshipDataDocument.md)
 - [StudioHomeMusicTilesItemsMultiRelationshipObject](docs/StudioHomeMusicTilesItemsMultiRelationshipObject.md)
 - [StudioHomeMusicTilesItemsResourceIdentifier](docs/StudioHomeMusicTilesItemsResourceIdentifier.md)
 - [StudioHomeMusicTilesItemsResourceIdentifierMeta](docs/StudioHomeMusicTilesItemsResourceIdentifierMeta.md)
 - [StudioHomeMusicTilesRelationships](docs/StudioHomeMusicTilesRelationships.md)
 - [StudioHomeMusicTilesResourceObject](docs/StudioHomeMusicTilesResourceObject.md)
 - [StudioHomeMusicTilesSingleResourceDataDocument](docs/StudioHomeMusicTilesSingleResourceDataDocument.md)
 - [SubscriptionPriceChangeDecisionsAttributes](docs/SubscriptionPriceChangeDecisionsAttributes.md)
 - [SubscriptionPriceChangeDecisionsCreateOperationPayload](docs/SubscriptionPriceChangeDecisionsCreateOperationPayload.md)
 - [SubscriptionPriceChangeDecisionsCreateOperationPayloadData](docs/SubscriptionPriceChangeDecisionsCreateOperationPayloadData.md)
 - [SubscriptionPriceChangeDecisionsCreateOperationPayloadDataAttributes](docs/SubscriptionPriceChangeDecisionsCreateOperationPayloadDataAttributes.md)
 - [SubscriptionPriceChangeDecisionsCreateOperationPayloadDataRelationships](docs/SubscriptionPriceChangeDecisionsCreateOperationPayloadDataRelationships.md)
 - [SubscriptionPriceChangeDecisionsCreateOperationPayloadDataRelationshipsPriceChange](docs/SubscriptionPriceChangeDecisionsCreateOperationPayloadDataRelationshipsPriceChange.md)
 - [SubscriptionPriceChangeDecisionsCreateOperationPayloadDataRelationshipsPriceChangeData](docs/SubscriptionPriceChangeDecisionsCreateOperationPayloadDataRelationshipsPriceChangeData.md)
 - [SubscriptionPriceChangeDecisionsCreateResource409ResponseBody](docs/SubscriptionPriceChangeDecisionsCreateResource409ResponseBody.md)
 - [SubscriptionPriceChangeDecisionsCreateSingleResourceDataDocument](docs/SubscriptionPriceChangeDecisionsCreateSingleResourceDataDocument.md)
 - [SubscriptionPriceChangeDecisionsMultiResourceDataDocument](docs/SubscriptionPriceChangeDecisionsMultiResourceDataDocument.md)
 - [SubscriptionPriceChangeDecisionsPriceChangeSingleRelationshipDataDocument](docs/SubscriptionPriceChangeDecisionsPriceChangeSingleRelationshipDataDocument.md)
 - [SubscriptionPriceChangeDecisionsPriceChangeSingleRelationshipObject](docs/SubscriptionPriceChangeDecisionsPriceChangeSingleRelationshipObject.md)
 - [SubscriptionPriceChangeDecisionsRelationships](docs/SubscriptionPriceChangeDecisionsRelationships.md)
 - [SubscriptionPriceChangeDecisionsResourceObject](docs/SubscriptionPriceChangeDecisionsResourceObject.md)
 - [SubscriptionPriceChangeDecisionsUpdateOperationPayload](docs/SubscriptionPriceChangeDecisionsUpdateOperationPayload.md)
 - [SubscriptionPriceChangeDecisionsUpdateOperationPayloadData](docs/SubscriptionPriceChangeDecisionsUpdateOperationPayloadData.md)
 - [SubscriptionPriceChangeDecisionsUpdateOperationPayloadDataAttributes](docs/SubscriptionPriceChangeDecisionsUpdateOperationPayloadDataAttributes.md)
 - [SubscriptionPriceChangeDecisionsUpdateResource409ResponseBody](docs/SubscriptionPriceChangeDecisionsUpdateResource409ResponseBody.md)
 - [SubscriptionPriceChangeDecisionsUpdateSingleResourceDataDocument](docs/SubscriptionPriceChangeDecisionsUpdateSingleResourceDataDocument.md)
 - [TemporaryUserTokensCreateOperationPayload](docs/TemporaryUserTokensCreateOperationPayload.md)
 - [TemporaryUserTokensCreateOperationPayloadData](docs/TemporaryUserTokensCreateOperationPayloadData.md)
 - [TemporaryUserTokensCreateSingleResourceDataDocument](docs/TemporaryUserTokensCreateSingleResourceDataDocument.md)
 - [TemporaryUserTokensOwnersMultiRelationshipDataDocument](docs/TemporaryUserTokensOwnersMultiRelationshipDataDocument.md)
 - [TemporaryUserTokensOwnersMultiRelationshipObject](docs/TemporaryUserTokensOwnersMultiRelationshipObject.md)
 - [TemporaryUserTokensRelationships](docs/TemporaryUserTokensRelationships.md)
 - [TemporaryUserTokensResourceObject](docs/TemporaryUserTokensResourceObject.md)
 - [TemporaryUserTokensSingleResourceDataDocument](docs/TemporaryUserTokensSingleResourceDataDocument.md)
 - [TermsAttributes](docs/TermsAttributes.md)
 - [TermsMultiResourceDataDocument](docs/TermsMultiResourceDataDocument.md)
 - [TermsResourceObject](docs/TermsResourceObject.md)
 - [TermsResourceObjectMeta](docs/TermsResourceObjectMeta.md)
 - [TermsSingleResourceDataDocument](docs/TermsSingleResourceDataDocument.md)
 - [ThirdPartyLyricsProvider](docs/ThirdPartyLyricsProvider.md)
 - [TidalLyricsProvider](docs/TidalLyricsProvider.md)
 - [TopLevelIncluded](docs/TopLevelIncluded.md)
 - [TrackFilesAttributes](docs/TrackFilesAttributes.md)
 - [TrackFilesReadById403ResponseBody](docs/TrackFilesReadById403ResponseBody.md)
 - [TrackFilesReadById403ResponseBodyErrorsInner](docs/TrackFilesReadById403ResponseBodyErrorsInner.md)
 - [TrackFilesReadById404ResponseBody](docs/TrackFilesReadById404ResponseBody.md)
 - [TrackFilesReadById404ResponseBodyErrorsInner](docs/TrackFilesReadById404ResponseBodyErrorsInner.md)
 - [TrackFilesResourceObject](docs/TrackFilesResourceObject.md)
 - [TrackFilesSingleResourceDataDocument](docs/TrackFilesSingleResourceDataDocument.md)
 - [TrackInfo](docs/TrackInfo.md)
 - [TrackManifestsAttributes](docs/TrackManifestsAttributes.md)
 - [TrackManifestsReadById403ResponseBody](docs/TrackManifestsReadById403ResponseBody.md)
 - [TrackManifestsReadById404ResponseBody](docs/TrackManifestsReadById404ResponseBody.md)
 - [TrackManifestsResourceObject](docs/TrackManifestsResourceObject.md)
 - [TrackManifestsSingleResourceDataDocument](docs/TrackManifestsSingleResourceDataDocument.md)
 - [TrackSourceFilesAttributes](docs/TrackSourceFilesAttributes.md)
 - [TrackSourceFilesCommentSummarySingleRelationshipDataDocument](docs/TrackSourceFilesCommentSummarySingleRelationshipDataDocument.md)
 - [TrackSourceFilesCommentSummarySingleRelationshipObject](docs/TrackSourceFilesCommentSummarySingleRelationshipObject.md)
 - [TrackSourceFilesCreateOperationPayload](docs/TrackSourceFilesCreateOperationPayload.md)
 - [TrackSourceFilesCreateOperationPayloadData](docs/TrackSourceFilesCreateOperationPayloadData.md)
 - [TrackSourceFilesCreateOperationPayloadDataAttributes](docs/TrackSourceFilesCreateOperationPayloadDataAttributes.md)
 - [TrackSourceFilesCreateOperationPayloadDataRelationships](docs/TrackSourceFilesCreateOperationPayloadDataRelationships.md)
 - [TrackSourceFilesCreateOperationPayloadDataRelationshipsTrack](docs/TrackSourceFilesCreateOperationPayloadDataRelationshipsTrack.md)
 - [TrackSourceFilesCreateOperationPayloadDataRelationshipsTrackData](docs/TrackSourceFilesCreateOperationPayloadDataRelationshipsTrackData.md)
 - [TrackSourceFilesCreateResource400ResponseBody](docs/TrackSourceFilesCreateResource400ResponseBody.md)
 - [TrackSourceFilesCreateResource400ResponseBodyErrorsInner](docs/TrackSourceFilesCreateResource400ResponseBodyErrorsInner.md)
 - [TrackSourceFilesCreateResource403ResponseBody](docs/TrackSourceFilesCreateResource403ResponseBody.md)
 - [TrackSourceFilesCreateResource403ResponseBodyErrorsInner](docs/TrackSourceFilesCreateResource403ResponseBodyErrorsInner.md)
 - [TrackSourceFilesCreateSingleResourceDataDocument](docs/TrackSourceFilesCreateSingleResourceDataDocument.md)
 - [TrackSourceFilesOwnersMultiRelationshipDataDocument](docs/TrackSourceFilesOwnersMultiRelationshipDataDocument.md)
 - [TrackSourceFilesOwnersMultiRelationshipObject](docs/TrackSourceFilesOwnersMultiRelationshipObject.md)
 - [TrackSourceFilesReactionSummarySingleRelationshipDataDocument](docs/TrackSourceFilesReactionSummarySingleRelationshipDataDocument.md)
 - [TrackSourceFilesReactionSummarySingleRelationshipObject](docs/TrackSourceFilesReactionSummarySingleRelationshipObject.md)
 - [TrackSourceFilesRelationships](docs/TrackSourceFilesRelationships.md)
 - [TrackSourceFilesResourceObject](docs/TrackSourceFilesResourceObject.md)
 - [TrackSourceFilesSingleResourceDataDocument](docs/TrackSourceFilesSingleResourceDataDocument.md)
 - [TrackSourceFilesTrackResourceIdentifier](docs/TrackSourceFilesTrackResourceIdentifier.md)
 - [TrackSourceFilesTrackResourceIdentifierMeta](docs/TrackSourceFilesTrackResourceIdentifierMeta.md)
 - [TrackSourceFilesTrackSingleRelationshipDataDocument](docs/TrackSourceFilesTrackSingleRelationshipDataDocument.md)
 - [TrackSourceFilesTrackSingleRelationshipObject](docs/TrackSourceFilesTrackSingleRelationshipObject.md)
 - [TrackStatisticsAttributes](docs/TrackStatisticsAttributes.md)
 - [TrackStatisticsOwnersMultiRelationshipDataDocument](docs/TrackStatisticsOwnersMultiRelationshipDataDocument.md)
 - [TrackStatisticsOwnersMultiRelationshipObject](docs/TrackStatisticsOwnersMultiRelationshipObject.md)
 - [TrackStatisticsRelationships](docs/TrackStatisticsRelationships.md)
 - [TrackStatisticsResourceObject](docs/TrackStatisticsResourceObject.md)
 - [TrackStatisticsSingleResourceDataDocument](docs/TrackStatisticsSingleResourceDataDocument.md)
 - [TracksAlbumsMultiRelationshipDataDocument](docs/TracksAlbumsMultiRelationshipDataDocument.md)
 - [TracksAlbumsMultiRelationshipObject](docs/TracksAlbumsMultiRelationshipObject.md)
 - [TracksAlbumsRelationshipUpdateOperationPayload](docs/TracksAlbumsRelationshipUpdateOperationPayload.md)
 - [TracksAlbumsRelationshipUpdateOperationPayloadData](docs/TracksAlbumsRelationshipUpdateOperationPayloadData.md)
 - [TracksAlbumsResourceIdentifier](docs/TracksAlbumsResourceIdentifier.md)
 - [TracksAlbumsResourceIdentifierMeta](docs/TracksAlbumsResourceIdentifierMeta.md)
 - [TracksAlbumsUpdateMultiDataRelationship400ResponseBody](docs/TracksAlbumsUpdateMultiDataRelationship400ResponseBody.md)
 - [TracksAlbumsUpdateMultiDataRelationship403ResponseBody](docs/TracksAlbumsUpdateMultiDataRelationship403ResponseBody.md)
 - [TracksArtistsMultiRelationshipDataDocument](docs/TracksArtistsMultiRelationshipDataDocument.md)
 - [TracksArtistsMultiRelationshipObject](docs/TracksArtistsMultiRelationshipObject.md)
 - [TracksArtistsRelationshipUpdateOperationPayload](docs/TracksArtistsRelationshipUpdateOperationPayload.md)
 - [TracksArtistsRelationshipUpdateOperationPayloadData](docs/TracksArtistsRelationshipUpdateOperationPayloadData.md)
 - [TracksArtistsUpdateMultiDataRelationship400ResponseBody](docs/TracksArtistsUpdateMultiDataRelationship400ResponseBody.md)
 - [TracksArtistsUpdateMultiDataRelationship403ResponseBody](docs/TracksArtistsUpdateMultiDataRelationship403ResponseBody.md)
 - [TracksAttributes](docs/TracksAttributes.md)
 - [TracksCreateOperationPayload](docs/TracksCreateOperationPayload.md)
 - [TracksCreateOperationPayloadData](docs/TracksCreateOperationPayloadData.md)
 - [TracksCreateOperationPayloadDataAttributes](docs/TracksCreateOperationPayloadDataAttributes.md)
 - [TracksCreateOperationPayloadDataRelationships](docs/TracksCreateOperationPayloadDataRelationships.md)
 - [TracksCreateOperationPayloadDataRelationshipsAlbums](docs/TracksCreateOperationPayloadDataRelationshipsAlbums.md)
 - [TracksCreateOperationPayloadDataRelationshipsAlbumsData](docs/TracksCreateOperationPayloadDataRelationshipsAlbumsData.md)
 - [TracksCreateOperationPayloadDataRelationshipsArtists](docs/TracksCreateOperationPayloadDataRelationshipsArtists.md)
 - [TracksCreateOperationPayloadDataRelationshipsArtistsData](docs/TracksCreateOperationPayloadDataRelationshipsArtistsData.md)
 - [TracksCreateOperationPayloadDataRelationshipsGenres](docs/TracksCreateOperationPayloadDataRelationshipsGenres.md)
 - [TracksCreateOperationPayloadDataRelationshipsGenresData](docs/TracksCreateOperationPayloadDataRelationshipsGenresData.md)
 - [TracksCreateResource400ResponseBody](docs/TracksCreateResource400ResponseBody.md)
 - [TracksCreateResource403ResponseBody](docs/TracksCreateResource403ResponseBody.md)
 - [TracksCreateSingleResourceDataDocument](docs/TracksCreateSingleResourceDataDocument.md)
 - [TracksCreditsMultiRelationshipDataDocument](docs/TracksCreditsMultiRelationshipDataDocument.md)
 - [TracksCreditsMultiRelationshipObject](docs/TracksCreditsMultiRelationshipObject.md)
 - [TracksDeleteResource400ResponseBody](docs/TracksDeleteResource400ResponseBody.md)
 - [TracksDeleteResource403ResponseBody](docs/TracksDeleteResource403ResponseBody.md)
 - [TracksDownloadSingleRelationshipDataDocument](docs/TracksDownloadSingleRelationshipDataDocument.md)
 - [TracksDownloadSingleRelationshipObject](docs/TracksDownloadSingleRelationshipObject.md)
 - [TracksGenresMultiRelationshipDataDocument](docs/TracksGenresMultiRelationshipDataDocument.md)
 - [TracksGenresMultiRelationshipObject](docs/TracksGenresMultiRelationshipObject.md)
 - [TracksLyricsMultiRelationshipDataDocument](docs/TracksLyricsMultiRelationshipDataDocument.md)
 - [TracksLyricsMultiRelationshipObject](docs/TracksLyricsMultiRelationshipObject.md)
 - [TracksMetadataStatusAttributes](docs/TracksMetadataStatusAttributes.md)
 - [TracksMetadataStatusResourceObject](docs/TracksMetadataStatusResourceObject.md)
 - [TracksMetadataStatusSingleRelationshipDataDocument](docs/TracksMetadataStatusSingleRelationshipDataDocument.md)
 - [TracksMetadataStatusSingleRelationshipObject](docs/TracksMetadataStatusSingleRelationshipObject.md)
 - [TracksMetadataStatusSingleResourceDataDocument](docs/TracksMetadataStatusSingleResourceDataDocument.md)
 - [TracksMultiResourceDataDocument](docs/TracksMultiResourceDataDocument.md)
 - [TracksOwnersMultiRelationshipDataDocument](docs/TracksOwnersMultiRelationshipDataDocument.md)
 - [TracksOwnersMultiRelationshipObject](docs/TracksOwnersMultiRelationshipObject.md)
 - [TracksPriceConfigSingleRelationshipDataDocument](docs/TracksPriceConfigSingleRelationshipDataDocument.md)
 - [TracksPriceConfigSingleRelationshipObject](docs/TracksPriceConfigSingleRelationshipObject.md)
 - [TracksProvidersMultiRelationshipDataDocument](docs/TracksProvidersMultiRelationshipDataDocument.md)
 - [TracksProvidersMultiRelationshipObject](docs/TracksProvidersMultiRelationshipObject.md)
 - [TracksRadioMultiRelationshipDataDocument](docs/TracksRadioMultiRelationshipDataDocument.md)
 - [TracksRadioMultiRelationshipObject](docs/TracksRadioMultiRelationshipObject.md)
 - [TracksRelationships](docs/TracksRelationships.md)
 - [TracksReplacementResourceIdentifier](docs/TracksReplacementResourceIdentifier.md)
 - [TracksReplacementResourceIdentifierMeta](docs/TracksReplacementResourceIdentifierMeta.md)
 - [TracksReplacementSingleRelationshipDataDocument](docs/TracksReplacementSingleRelationshipDataDocument.md)
 - [TracksReplacementSingleRelationshipObject](docs/TracksReplacementSingleRelationshipObject.md)
 - [TracksResourceObject](docs/TracksResourceObject.md)
 - [TracksSharesMultiRelationshipDataDocument](docs/TracksSharesMultiRelationshipDataDocument.md)
 - [TracksSharesMultiRelationshipObject](docs/TracksSharesMultiRelationshipObject.md)
 - [TracksSimilarTracksMultiRelationshipDataDocument](docs/TracksSimilarTracksMultiRelationshipDataDocument.md)
 - [TracksSimilarTracksMultiRelationshipObject](docs/TracksSimilarTracksMultiRelationshipObject.md)
 - [TracksSimilarTracksResourceIdentifier](docs/TracksSimilarTracksResourceIdentifier.md)
 - [TracksSimilarTracksResourceIdentifierMeta](docs/TracksSimilarTracksResourceIdentifierMeta.md)
 - [TracksSingleResourceDataDocument](docs/TracksSingleResourceDataDocument.md)
 - [TracksSourceFileSingleRelationshipDataDocument](docs/TracksSourceFileSingleRelationshipDataDocument.md)
 - [TracksSourceFileSingleRelationshipObject](docs/TracksSourceFileSingleRelationshipObject.md)
 - [TracksSuggestedTracksMultiRelationshipDataDocument](docs/TracksSuggestedTracksMultiRelationshipDataDocument.md)
 - [TracksSuggestedTracksMultiRelationshipObject](docs/TracksSuggestedTracksMultiRelationshipObject.md)
 - [TracksSuggestedTracksResourceIdentifier](docs/TracksSuggestedTracksResourceIdentifier.md)
 - [TracksSuggestedTracksResourceIdentifierMeta](docs/TracksSuggestedTracksResourceIdentifierMeta.md)
 - [TracksTrackStatisticsSingleRelationshipDataDocument](docs/TracksTrackStatisticsSingleRelationshipDataDocument.md)
 - [TracksTrackStatisticsSingleRelationshipObject](docs/TracksTrackStatisticsSingleRelationshipObject.md)
 - [TracksUpdateOperationPayload](docs/TracksUpdateOperationPayload.md)
 - [TracksUpdateOperationPayloadData](docs/TracksUpdateOperationPayloadData.md)
 - [TracksUpdateOperationPayloadDataAttributes](docs/TracksUpdateOperationPayloadDataAttributes.md)
 - [TracksUpdateOperationPayloadDataRelationships](docs/TracksUpdateOperationPayloadDataRelationships.md)
 - [TracksUpdateOperationPayloadDataRelationshipsGenres](docs/TracksUpdateOperationPayloadDataRelationshipsGenres.md)
 - [TracksUpdateOperationPayloadDataRelationshipsGenresData](docs/TracksUpdateOperationPayloadDataRelationshipsGenresData.md)
 - [TracksUpdateResource400ResponseBody](docs/TracksUpdateResource400ResponseBody.md)
 - [TracksUpdateResource400ResponseBodyErrorsInner](docs/TracksUpdateResource400ResponseBodyErrorsInner.md)
 - [TracksUpdateResource403ResponseBody](docs/TracksUpdateResource403ResponseBody.md)
 - [TracksUsageRulesSingleRelationshipDataDocument](docs/TracksUsageRulesSingleRelationshipDataDocument.md)
 - [TracksUsageRulesSingleRelationshipObject](docs/TracksUsageRulesSingleRelationshipObject.md)
 - [UsageRulesAttributes](docs/UsageRulesAttributes.md)
 - [UsageRulesCreateOperationPayload](docs/UsageRulesCreateOperationPayload.md)
 - [UsageRulesCreateOperationPayloadData](docs/UsageRulesCreateOperationPayloadData.md)
 - [UsageRulesCreateOperationPayloadDataAttributes](docs/UsageRulesCreateOperationPayloadDataAttributes.md)
 - [UsageRulesCreateOperationPayloadDataRelationships](docs/UsageRulesCreateOperationPayloadDataRelationships.md)
 - [UsageRulesCreateOperationPayloadDataRelationshipsSubject](docs/UsageRulesCreateOperationPayloadDataRelationshipsSubject.md)
 - [UsageRulesCreateOperationPayloadSubject](docs/UsageRulesCreateOperationPayloadSubject.md)
 - [UsageRulesCreateResource400ResponseBody](docs/UsageRulesCreateResource400ResponseBody.md)
 - [UsageRulesCreateResource403ResponseBody](docs/UsageRulesCreateResource403ResponseBody.md)
 - [UsageRulesCreateSingleResourceDataDocument](docs/UsageRulesCreateSingleResourceDataDocument.md)
 - [UsageRulesResourceObject](docs/UsageRulesResourceObject.md)
 - [UsageRulesSingleResourceDataDocument](docs/UsageRulesSingleResourceDataDocument.md)
 - [UserCollection](docs/UserCollection.md)
 - [UserCollectionAlbumsAttributes](docs/UserCollectionAlbumsAttributes.md)
 - [UserCollectionAlbumsItemsAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserCollectionAlbumsItemsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserCollectionAlbumsItemsAddMultiDataRelationshipWithResponse409ResponseBodyErrorsInner](docs/UserCollectionAlbumsItemsAddMultiDataRelationshipWithResponse409ResponseBodyErrorsInner.md)
 - [UserCollectionAlbumsItemsAddMultiRelationshipDataDocument](docs/UserCollectionAlbumsItemsAddMultiRelationshipDataDocument.md)
 - [UserCollectionAlbumsItemsAddMultiRelationshipDataDocumentMeta](docs/UserCollectionAlbumsItemsAddMultiRelationshipDataDocumentMeta.md)
 - [UserCollectionAlbumsItemsAddResourceIdentifier](docs/UserCollectionAlbumsItemsAddResourceIdentifier.md)
 - [UserCollectionAlbumsItemsAddResourceIdentifierMeta](docs/UserCollectionAlbumsItemsAddResourceIdentifierMeta.md)
 - [UserCollectionAlbumsItemsMultiRelationshipDataDocument](docs/UserCollectionAlbumsItemsMultiRelationshipDataDocument.md)
 - [UserCollectionAlbumsItemsMultiRelationshipObject](docs/UserCollectionAlbumsItemsMultiRelationshipObject.md)
 - [UserCollectionAlbumsItemsReadMultiDataRelationship403ResponseBody](docs/UserCollectionAlbumsItemsReadMultiDataRelationship403ResponseBody.md)
 - [UserCollectionAlbumsItemsRelationshipAddOperationPayload](docs/UserCollectionAlbumsItemsRelationshipAddOperationPayload.md)
 - [UserCollectionAlbumsItemsRelationshipAddOperationPayloadData](docs/UserCollectionAlbumsItemsRelationshipAddOperationPayloadData.md)
 - [UserCollectionAlbumsItemsRelationshipAddOperationPayloadDataMeta](docs/UserCollectionAlbumsItemsRelationshipAddOperationPayloadDataMeta.md)
 - [UserCollectionAlbumsItemsRelationshipAddOperationResponseMetaSkippedItem](docs/UserCollectionAlbumsItemsRelationshipAddOperationResponseMetaSkippedItem.md)
 - [UserCollectionAlbumsItemsRelationshipRemoveOperationPayload](docs/UserCollectionAlbumsItemsRelationshipRemoveOperationPayload.md)
 - [UserCollectionAlbumsItemsRelationshipRemoveOperationPayloadData](docs/UserCollectionAlbumsItemsRelationshipRemoveOperationPayloadData.md)
 - [UserCollectionAlbumsItemsResourceIdentifier](docs/UserCollectionAlbumsItemsResourceIdentifier.md)
 - [UserCollectionAlbumsItemsResourceIdentifierMeta](docs/UserCollectionAlbumsItemsResourceIdentifierMeta.md)
 - [UserCollectionAlbumsOwnersMultiRelationshipDataDocument](docs/UserCollectionAlbumsOwnersMultiRelationshipDataDocument.md)
 - [UserCollectionAlbumsOwnersMultiRelationshipObject](docs/UserCollectionAlbumsOwnersMultiRelationshipObject.md)
 - [UserCollectionAlbumsRelationships](docs/UserCollectionAlbumsRelationships.md)
 - [UserCollectionAlbumsResourceObject](docs/UserCollectionAlbumsResourceObject.md)
 - [UserCollectionAlbumsSingleResourceDataDocument](docs/UserCollectionAlbumsSingleResourceDataDocument.md)
 - [UserCollectionArtistsAttributes](docs/UserCollectionArtistsAttributes.md)
 - [UserCollectionArtistsItemsAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserCollectionArtistsItemsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserCollectionArtistsItemsAddMultiRelationshipDataDocument](docs/UserCollectionArtistsItemsAddMultiRelationshipDataDocument.md)
 - [UserCollectionArtistsItemsAddMultiRelationshipDataDocumentMeta](docs/UserCollectionArtistsItemsAddMultiRelationshipDataDocumentMeta.md)
 - [UserCollectionArtistsItemsAddResourceIdentifier](docs/UserCollectionArtistsItemsAddResourceIdentifier.md)
 - [UserCollectionArtistsItemsAddResourceIdentifierMeta](docs/UserCollectionArtistsItemsAddResourceIdentifierMeta.md)
 - [UserCollectionArtistsItemsMultiRelationshipDataDocument](docs/UserCollectionArtistsItemsMultiRelationshipDataDocument.md)
 - [UserCollectionArtistsItemsMultiRelationshipObject](docs/UserCollectionArtistsItemsMultiRelationshipObject.md)
 - [UserCollectionArtistsItemsReadMultiDataRelationship403ResponseBody](docs/UserCollectionArtistsItemsReadMultiDataRelationship403ResponseBody.md)
 - [UserCollectionArtistsItemsRelationshipAddOperationPayload](docs/UserCollectionArtistsItemsRelationshipAddOperationPayload.md)
 - [UserCollectionArtistsItemsRelationshipAddOperationPayloadData](docs/UserCollectionArtistsItemsRelationshipAddOperationPayloadData.md)
 - [UserCollectionArtistsItemsRelationshipAddOperationPayloadDataMeta](docs/UserCollectionArtistsItemsRelationshipAddOperationPayloadDataMeta.md)
 - [UserCollectionArtistsItemsRelationshipAddOperationResponseMetaSkippedItem](docs/UserCollectionArtistsItemsRelationshipAddOperationResponseMetaSkippedItem.md)
 - [UserCollectionArtistsItemsRelationshipRemoveOperationPayload](docs/UserCollectionArtistsItemsRelationshipRemoveOperationPayload.md)
 - [UserCollectionArtistsItemsRelationshipRemoveOperationPayloadData](docs/UserCollectionArtistsItemsRelationshipRemoveOperationPayloadData.md)
 - [UserCollectionArtistsItemsResourceIdentifier](docs/UserCollectionArtistsItemsResourceIdentifier.md)
 - [UserCollectionArtistsItemsResourceIdentifierMeta](docs/UserCollectionArtistsItemsResourceIdentifierMeta.md)
 - [UserCollectionArtistsOwnersMultiRelationshipDataDocument](docs/UserCollectionArtistsOwnersMultiRelationshipDataDocument.md)
 - [UserCollectionArtistsOwnersMultiRelationshipObject](docs/UserCollectionArtistsOwnersMultiRelationshipObject.md)
 - [UserCollectionArtistsRelationships](docs/UserCollectionArtistsRelationships.md)
 - [UserCollectionArtistsResourceObject](docs/UserCollectionArtistsResourceObject.md)
 - [UserCollectionArtistsSingleResourceDataDocument](docs/UserCollectionArtistsSingleResourceDataDocument.md)
 - [UserCollectionFoldersAttributes](docs/UserCollectionFoldersAttributes.md)
 - [UserCollectionFoldersCreateOperationPayload](docs/UserCollectionFoldersCreateOperationPayload.md)
 - [UserCollectionFoldersCreateOperationPayloadData](docs/UserCollectionFoldersCreateOperationPayloadData.md)
 - [UserCollectionFoldersCreateOperationPayloadDataAttributes](docs/UserCollectionFoldersCreateOperationPayloadDataAttributes.md)
 - [UserCollectionFoldersCreateOperationPayloadDataRelationships](docs/UserCollectionFoldersCreateOperationPayloadDataRelationships.md)
 - [UserCollectionFoldersCreateOperationPayloadDataRelationshipsUserCollection](docs/UserCollectionFoldersCreateOperationPayloadDataRelationshipsUserCollection.md)
 - [UserCollectionFoldersCreateSingleResourceDataDocument](docs/UserCollectionFoldersCreateSingleResourceDataDocument.md)
 - [UserCollectionFoldersDeleteResource400ResponseBody](docs/UserCollectionFoldersDeleteResource400ResponseBody.md)
 - [UserCollectionFoldersDeleteResource400ResponseBodyErrorsInner](docs/UserCollectionFoldersDeleteResource400ResponseBodyErrorsInner.md)
 - [UserCollectionFoldersItemsMultiRelationshipDataDocument](docs/UserCollectionFoldersItemsMultiRelationshipDataDocument.md)
 - [UserCollectionFoldersItemsMultiRelationshipObject](docs/UserCollectionFoldersItemsMultiRelationshipObject.md)
 - [UserCollectionFoldersItemsRelationshipAddOperationPayload](docs/UserCollectionFoldersItemsRelationshipAddOperationPayload.md)
 - [UserCollectionFoldersItemsRelationshipAddOperationPayloadData](docs/UserCollectionFoldersItemsRelationshipAddOperationPayloadData.md)
 - [UserCollectionFoldersItemsRelationshipRemoveOperationPayload](docs/UserCollectionFoldersItemsRelationshipRemoveOperationPayload.md)
 - [UserCollectionFoldersItemsRelationshipRemoveOperationPayloadData](docs/UserCollectionFoldersItemsRelationshipRemoveOperationPayloadData.md)
 - [UserCollectionFoldersItemsResourceIdentifier](docs/UserCollectionFoldersItemsResourceIdentifier.md)
 - [UserCollectionFoldersItemsResourceIdentifierMeta](docs/UserCollectionFoldersItemsResourceIdentifierMeta.md)
 - [UserCollectionFoldersMultiResourceDataDocument](docs/UserCollectionFoldersMultiResourceDataDocument.md)
 - [UserCollectionFoldersOwnersMultiRelationshipDataDocument](docs/UserCollectionFoldersOwnersMultiRelationshipDataDocument.md)
 - [UserCollectionFoldersOwnersMultiRelationshipObject](docs/UserCollectionFoldersOwnersMultiRelationshipObject.md)
 - [UserCollectionFoldersRelationships](docs/UserCollectionFoldersRelationships.md)
 - [UserCollectionFoldersResourceObject](docs/UserCollectionFoldersResourceObject.md)
 - [UserCollectionFoldersSingleResourceDataDocument](docs/UserCollectionFoldersSingleResourceDataDocument.md)
 - [UserCollectionFoldersUpdateOperationPayload](docs/UserCollectionFoldersUpdateOperationPayload.md)
 - [UserCollectionFoldersUpdateOperationPayloadData](docs/UserCollectionFoldersUpdateOperationPayloadData.md)
 - [UserCollectionFoldersUpdateOperationPayloadDataAttributes](docs/UserCollectionFoldersUpdateOperationPayloadDataAttributes.md)
 - [UserCollectionFoldersUserCollectionSingleRelationshipDataDocument](docs/UserCollectionFoldersUserCollectionSingleRelationshipDataDocument.md)
 - [UserCollectionFoldersUserCollectionSingleRelationshipObject](docs/UserCollectionFoldersUserCollectionSingleRelationshipObject.md)
 - [UserCollectionPlaylistsAttributes](docs/UserCollectionPlaylistsAttributes.md)
 - [UserCollectionPlaylistsItemsAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserCollectionPlaylistsItemsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserCollectionPlaylistsItemsAddMultiRelationshipDataDocument](docs/UserCollectionPlaylistsItemsAddMultiRelationshipDataDocument.md)
 - [UserCollectionPlaylistsItemsAddMultiRelationshipDataDocumentMeta](docs/UserCollectionPlaylistsItemsAddMultiRelationshipDataDocumentMeta.md)
 - [UserCollectionPlaylistsItemsAddResourceIdentifier](docs/UserCollectionPlaylistsItemsAddResourceIdentifier.md)
 - [UserCollectionPlaylistsItemsAddResourceIdentifierMeta](docs/UserCollectionPlaylistsItemsAddResourceIdentifierMeta.md)
 - [UserCollectionPlaylistsItemsMultiRelationshipDataDocument](docs/UserCollectionPlaylistsItemsMultiRelationshipDataDocument.md)
 - [UserCollectionPlaylistsItemsMultiRelationshipObject](docs/UserCollectionPlaylistsItemsMultiRelationshipObject.md)
 - [UserCollectionPlaylistsItemsReadMultiDataRelationship403ResponseBody](docs/UserCollectionPlaylistsItemsReadMultiDataRelationship403ResponseBody.md)
 - [UserCollectionPlaylistsItemsRelationshipAddOperationPayload](docs/UserCollectionPlaylistsItemsRelationshipAddOperationPayload.md)
 - [UserCollectionPlaylistsItemsRelationshipAddOperationPayloadData](docs/UserCollectionPlaylistsItemsRelationshipAddOperationPayloadData.md)
 - [UserCollectionPlaylistsItemsRelationshipAddOperationPayloadDataMeta](docs/UserCollectionPlaylistsItemsRelationshipAddOperationPayloadDataMeta.md)
 - [UserCollectionPlaylistsItemsRelationshipAddOperationResponseMetaSkippedItem](docs/UserCollectionPlaylistsItemsRelationshipAddOperationResponseMetaSkippedItem.md)
 - [UserCollectionPlaylistsItemsRelationshipRemoveOperationPayload](docs/UserCollectionPlaylistsItemsRelationshipRemoveOperationPayload.md)
 - [UserCollectionPlaylistsItemsRelationshipRemoveOperationPayloadData](docs/UserCollectionPlaylistsItemsRelationshipRemoveOperationPayloadData.md)
 - [UserCollectionPlaylistsItemsResourceIdentifier](docs/UserCollectionPlaylistsItemsResourceIdentifier.md)
 - [UserCollectionPlaylistsItemsResourceIdentifierMeta](docs/UserCollectionPlaylistsItemsResourceIdentifierMeta.md)
 - [UserCollectionPlaylistsOwnersMultiRelationshipDataDocument](docs/UserCollectionPlaylistsOwnersMultiRelationshipDataDocument.md)
 - [UserCollectionPlaylistsOwnersMultiRelationshipObject](docs/UserCollectionPlaylistsOwnersMultiRelationshipObject.md)
 - [UserCollectionPlaylistsRelationships](docs/UserCollectionPlaylistsRelationships.md)
 - [UserCollectionPlaylistsResourceObject](docs/UserCollectionPlaylistsResourceObject.md)
 - [UserCollectionPlaylistsSingleResourceDataDocument](docs/UserCollectionPlaylistsSingleResourceDataDocument.md)
 - [UserCollectionSaveForLatersAttributes](docs/UserCollectionSaveForLatersAttributes.md)
 - [UserCollectionSaveForLatersItemsAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserCollectionSaveForLatersItemsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserCollectionSaveForLatersItemsAddMultiRelationshipDataDocument](docs/UserCollectionSaveForLatersItemsAddMultiRelationshipDataDocument.md)
 - [UserCollectionSaveForLatersItemsAddMultiRelationshipDataDocumentMeta](docs/UserCollectionSaveForLatersItemsAddMultiRelationshipDataDocumentMeta.md)
 - [UserCollectionSaveForLatersItemsAddResourceIdentifier](docs/UserCollectionSaveForLatersItemsAddResourceIdentifier.md)
 - [UserCollectionSaveForLatersItemsAddResourceIdentifierMeta](docs/UserCollectionSaveForLatersItemsAddResourceIdentifierMeta.md)
 - [UserCollectionSaveForLatersItemsMultiRelationshipDataDocument](docs/UserCollectionSaveForLatersItemsMultiRelationshipDataDocument.md)
 - [UserCollectionSaveForLatersItemsMultiRelationshipObject](docs/UserCollectionSaveForLatersItemsMultiRelationshipObject.md)
 - [UserCollectionSaveForLatersItemsRelationshipAddOperationPayload](docs/UserCollectionSaveForLatersItemsRelationshipAddOperationPayload.md)
 - [UserCollectionSaveForLatersItemsRelationshipAddOperationPayloadData](docs/UserCollectionSaveForLatersItemsRelationshipAddOperationPayloadData.md)
 - [UserCollectionSaveForLatersItemsRelationshipAddOperationResponseMetaSkippedItem](docs/UserCollectionSaveForLatersItemsRelationshipAddOperationResponseMetaSkippedItem.md)
 - [UserCollectionSaveForLatersItemsRelationshipRemoveOperationPayload](docs/UserCollectionSaveForLatersItemsRelationshipRemoveOperationPayload.md)
 - [UserCollectionSaveForLatersItemsRelationshipRemoveOperationPayloadData](docs/UserCollectionSaveForLatersItemsRelationshipRemoveOperationPayloadData.md)
 - [UserCollectionSaveForLatersItemsResourceIdentifier](docs/UserCollectionSaveForLatersItemsResourceIdentifier.md)
 - [UserCollectionSaveForLatersItemsResourceIdentifierMeta](docs/UserCollectionSaveForLatersItemsResourceIdentifierMeta.md)
 - [UserCollectionSaveForLatersOwnersMultiRelationshipDataDocument](docs/UserCollectionSaveForLatersOwnersMultiRelationshipDataDocument.md)
 - [UserCollectionSaveForLatersOwnersMultiRelationshipObject](docs/UserCollectionSaveForLatersOwnersMultiRelationshipObject.md)
 - [UserCollectionSaveForLatersRelationships](docs/UserCollectionSaveForLatersRelationships.md)
 - [UserCollectionSaveForLatersResourceObject](docs/UserCollectionSaveForLatersResourceObject.md)
 - [UserCollectionSaveForLatersSingleResourceDataDocument](docs/UserCollectionSaveForLatersSingleResourceDataDocument.md)
 - [UserCollectionTracksAttributes](docs/UserCollectionTracksAttributes.md)
 - [UserCollectionTracksItemsAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserCollectionTracksItemsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserCollectionTracksItemsAddMultiRelationshipDataDocument](docs/UserCollectionTracksItemsAddMultiRelationshipDataDocument.md)
 - [UserCollectionTracksItemsAddMultiRelationshipDataDocumentMeta](docs/UserCollectionTracksItemsAddMultiRelationshipDataDocumentMeta.md)
 - [UserCollectionTracksItemsAddResourceIdentifier](docs/UserCollectionTracksItemsAddResourceIdentifier.md)
 - [UserCollectionTracksItemsAddResourceIdentifierMeta](docs/UserCollectionTracksItemsAddResourceIdentifierMeta.md)
 - [UserCollectionTracksItemsMultiRelationshipDataDocument](docs/UserCollectionTracksItemsMultiRelationshipDataDocument.md)
 - [UserCollectionTracksItemsMultiRelationshipObject](docs/UserCollectionTracksItemsMultiRelationshipObject.md)
 - [UserCollectionTracksItemsReadMultiDataRelationship403ResponseBody](docs/UserCollectionTracksItemsReadMultiDataRelationship403ResponseBody.md)
 - [UserCollectionTracksItemsRelationshipAddOperationPayload](docs/UserCollectionTracksItemsRelationshipAddOperationPayload.md)
 - [UserCollectionTracksItemsRelationshipAddOperationPayloadData](docs/UserCollectionTracksItemsRelationshipAddOperationPayloadData.md)
 - [UserCollectionTracksItemsRelationshipAddOperationPayloadDataMeta](docs/UserCollectionTracksItemsRelationshipAddOperationPayloadDataMeta.md)
 - [UserCollectionTracksItemsRelationshipAddOperationResponseMetaSkippedItem](docs/UserCollectionTracksItemsRelationshipAddOperationResponseMetaSkippedItem.md)
 - [UserCollectionTracksItemsRelationshipRemoveOperationPayload](docs/UserCollectionTracksItemsRelationshipRemoveOperationPayload.md)
 - [UserCollectionTracksItemsRelationshipRemoveOperationPayloadData](docs/UserCollectionTracksItemsRelationshipRemoveOperationPayloadData.md)
 - [UserCollectionTracksItemsResourceIdentifier](docs/UserCollectionTracksItemsResourceIdentifier.md)
 - [UserCollectionTracksItemsResourceIdentifierMeta](docs/UserCollectionTracksItemsResourceIdentifierMeta.md)
 - [UserCollectionTracksOwnersMultiRelationshipDataDocument](docs/UserCollectionTracksOwnersMultiRelationshipDataDocument.md)
 - [UserCollectionTracksOwnersMultiRelationshipObject](docs/UserCollectionTracksOwnersMultiRelationshipObject.md)
 - [UserCollectionTracksRelationships](docs/UserCollectionTracksRelationships.md)
 - [UserCollectionTracksResourceObject](docs/UserCollectionTracksResourceObject.md)
 - [UserCollectionTracksSingleResourceDataDocument](docs/UserCollectionTracksSingleResourceDataDocument.md)
 - [UserCollectionVideosAttributes](docs/UserCollectionVideosAttributes.md)
 - [UserCollectionVideosItemsAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserCollectionVideosItemsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserCollectionVideosItemsAddMultiRelationshipDataDocument](docs/UserCollectionVideosItemsAddMultiRelationshipDataDocument.md)
 - [UserCollectionVideosItemsAddMultiRelationshipDataDocumentMeta](docs/UserCollectionVideosItemsAddMultiRelationshipDataDocumentMeta.md)
 - [UserCollectionVideosItemsAddResourceIdentifier](docs/UserCollectionVideosItemsAddResourceIdentifier.md)
 - [UserCollectionVideosItemsAddResourceIdentifierMeta](docs/UserCollectionVideosItemsAddResourceIdentifierMeta.md)
 - [UserCollectionVideosItemsMultiRelationshipDataDocument](docs/UserCollectionVideosItemsMultiRelationshipDataDocument.md)
 - [UserCollectionVideosItemsMultiRelationshipObject](docs/UserCollectionVideosItemsMultiRelationshipObject.md)
 - [UserCollectionVideosItemsReadMultiDataRelationship403ResponseBody](docs/UserCollectionVideosItemsReadMultiDataRelationship403ResponseBody.md)
 - [UserCollectionVideosItemsRelationshipAddOperationPayload](docs/UserCollectionVideosItemsRelationshipAddOperationPayload.md)
 - [UserCollectionVideosItemsRelationshipAddOperationPayloadData](docs/UserCollectionVideosItemsRelationshipAddOperationPayloadData.md)
 - [UserCollectionVideosItemsRelationshipAddOperationPayloadDataMeta](docs/UserCollectionVideosItemsRelationshipAddOperationPayloadDataMeta.md)
 - [UserCollectionVideosItemsRelationshipAddOperationResponseMetaSkippedItem](docs/UserCollectionVideosItemsRelationshipAddOperationResponseMetaSkippedItem.md)
 - [UserCollectionVideosItemsRelationshipRemoveOperationPayload](docs/UserCollectionVideosItemsRelationshipRemoveOperationPayload.md)
 - [UserCollectionVideosItemsRelationshipRemoveOperationPayloadData](docs/UserCollectionVideosItemsRelationshipRemoveOperationPayloadData.md)
 - [UserCollectionVideosItemsResourceIdentifier](docs/UserCollectionVideosItemsResourceIdentifier.md)
 - [UserCollectionVideosItemsResourceIdentifierMeta](docs/UserCollectionVideosItemsResourceIdentifierMeta.md)
 - [UserCollectionVideosOwnersMultiRelationshipDataDocument](docs/UserCollectionVideosOwnersMultiRelationshipDataDocument.md)
 - [UserCollectionVideosOwnersMultiRelationshipObject](docs/UserCollectionVideosOwnersMultiRelationshipObject.md)
 - [UserCollectionVideosRelationships](docs/UserCollectionVideosRelationships.md)
 - [UserCollectionVideosResourceObject](docs/UserCollectionVideosResourceObject.md)
 - [UserCollectionVideosSingleResourceDataDocument](docs/UserCollectionVideosSingleResourceDataDocument.md)
 - [UserDailyMixesItemsMultiRelationshipDataDocument](docs/UserDailyMixesItemsMultiRelationshipDataDocument.md)
 - [UserDailyMixesItemsMultiRelationshipObject](docs/UserDailyMixesItemsMultiRelationshipObject.md)
 - [UserDailyMixesRelationships](docs/UserDailyMixesRelationships.md)
 - [UserDailyMixesResourceObject](docs/UserDailyMixesResourceObject.md)
 - [UserDailyMixesSingleResourceDataDocument](docs/UserDailyMixesSingleResourceDataDocument.md)
 - [UserDataExportRequestsAttributes](docs/UserDataExportRequestsAttributes.md)
 - [UserDataExportRequestsCreateOperationPayload](docs/UserDataExportRequestsCreateOperationPayload.md)
 - [UserDataExportRequestsCreateOperationPayloadData](docs/UserDataExportRequestsCreateOperationPayloadData.md)
 - [UserDataExportRequestsCreateOperationPayloadDataAttributes](docs/UserDataExportRequestsCreateOperationPayloadDataAttributes.md)
 - [UserDataExportRequestsCreateSingleResourceDataDocument](docs/UserDataExportRequestsCreateSingleResourceDataDocument.md)
 - [UserDataExportRequestsResourceObject](docs/UserDataExportRequestsResourceObject.md)
 - [UserDataExportsAttributes](docs/UserDataExportsAttributes.md)
 - [UserDataExportsCreateOperationPayload](docs/UserDataExportsCreateOperationPayload.md)
 - [UserDataExportsCreateOperationPayloadData](docs/UserDataExportsCreateOperationPayloadData.md)
 - [UserDataExportsCreateOperationPayloadDataAttributes](docs/UserDataExportsCreateOperationPayloadDataAttributes.md)
 - [UserDataExportsCreateOperationPayloadMeta](docs/UserDataExportsCreateOperationPayloadMeta.md)
 - [UserDataExportsCreateResource400ResponseBody](docs/UserDataExportsCreateResource400ResponseBody.md)
 - [UserDataExportsCreateResource400ResponseBodyErrorsInner](docs/UserDataExportsCreateResource400ResponseBodyErrorsInner.md)
 - [UserDataExportsCreateResource409ResponseBody](docs/UserDataExportsCreateResource409ResponseBody.md)
 - [UserDataExportsCreateResource409ResponseBodyErrorsInner](docs/UserDataExportsCreateResource409ResponseBodyErrorsInner.md)
 - [UserDataExportsCreateSingleResourceDataDocument](docs/UserDataExportsCreateSingleResourceDataDocument.md)
 - [UserDataExportsMultiResourceDataDocument](docs/UserDataExportsMultiResourceDataDocument.md)
 - [UserDataExportsOwnersMultiRelationshipDataDocument](docs/UserDataExportsOwnersMultiRelationshipDataDocument.md)
 - [UserDataExportsOwnersMultiRelationshipObject](docs/UserDataExportsOwnersMultiRelationshipObject.md)
 - [UserDataExportsRelationships](docs/UserDataExportsRelationships.md)
 - [UserDataExportsResourceObject](docs/UserDataExportsResourceObject.md)
 - [UserDataExportsSingleResourceDataDocument](docs/UserDataExportsSingleResourceDataDocument.md)
 - [UserDiscoveryMixesItemsMultiRelationshipDataDocument](docs/UserDiscoveryMixesItemsMultiRelationshipDataDocument.md)
 - [UserDiscoveryMixesItemsMultiRelationshipObject](docs/UserDiscoveryMixesItemsMultiRelationshipObject.md)
 - [UserDiscoveryMixesRelationships](docs/UserDiscoveryMixesRelationships.md)
 - [UserDiscoveryMixesResourceObject](docs/UserDiscoveryMixesResourceObject.md)
 - [UserDiscoveryMixesSingleResourceDataDocument](docs/UserDiscoveryMixesSingleResourceDataDocument.md)
 - [UserFeedItemActivityDetails](docs/UserFeedItemActivityDetails.md)
 - [UserFeedItemAlbumFavouritedDetails](docs/UserFeedItemAlbumFavouritedDetails.md)
 - [UserFeedItemAlbumReleasedDetails](docs/UserFeedItemAlbumReleasedDetails.md)
 - [UserFeedItemAlbumSharedDetails](docs/UserFeedItemAlbumSharedDetails.md)
 - [UserFeedItemArtistFollowedDetails](docs/UserFeedItemArtistFollowedDetails.md)
 - [UserFeedItemCommentRepliedDetails](docs/UserFeedItemCommentRepliedDetails.md)
 - [UserFeedItemCopyrightFlaggedDetails](docs/UserFeedItemCopyrightFlaggedDetails.md)
 - [UserFeedItemFolderJoinedDetails](docs/UserFeedItemFolderJoinedDetails.md)
 - [UserFeedItemHistoryMixReadyDetails](docs/UserFeedItemHistoryMixReadyDetails.md)
 - [UserFeedItemPlaylistUpdatedDetails](docs/UserFeedItemPlaylistUpdatedDetails.md)
 - [UserFeedItemTrackFavouritedDetails](docs/UserFeedItemTrackFavouritedDetails.md)
 - [UserFeedItemTrackPlayMilestoneDetails](docs/UserFeedItemTrackPlayMilestoneDetails.md)
 - [UserFeedItemTrackPlaylistedDetails](docs/UserFeedItemTrackPlaylistedDetails.md)
 - [UserFeedItemTrackSourceFileCommentedDetails](docs/UserFeedItemTrackSourceFileCommentedDetails.md)
 - [UserFeedItemsActorsMultiRelationshipDataDocument](docs/UserFeedItemsActorsMultiRelationshipDataDocument.md)
 - [UserFeedItemsActorsMultiRelationshipObject](docs/UserFeedItemsActorsMultiRelationshipObject.md)
 - [UserFeedItemsAttributes](docs/UserFeedItemsAttributes.md)
 - [UserFeedItemsCommentSingleRelationshipDataDocument](docs/UserFeedItemsCommentSingleRelationshipDataDocument.md)
 - [UserFeedItemsCommentSingleRelationshipObject](docs/UserFeedItemsCommentSingleRelationshipObject.md)
 - [UserFeedItemsMultiResourceDataDocument](docs/UserFeedItemsMultiResourceDataDocument.md)
 - [UserFeedItemsMultiResourceDataDocumentMeta](docs/UserFeedItemsMultiResourceDataDocumentMeta.md)
 - [UserFeedItemsRelationships](docs/UserFeedItemsRelationships.md)
 - [UserFeedItemsResourceObject](docs/UserFeedItemsResourceObject.md)
 - [UserFeedItemsSubjectResourceIdentifier](docs/UserFeedItemsSubjectResourceIdentifier.md)
 - [UserFeedItemsSubjectResourceIdentifierMeta](docs/UserFeedItemsSubjectResourceIdentifierMeta.md)
 - [UserFeedItemsSubjectSingleRelationshipDataDocument](docs/UserFeedItemsSubjectSingleRelationshipDataDocument.md)
 - [UserFeedItemsSubjectSingleRelationshipObject](docs/UserFeedItemsSubjectSingleRelationshipObject.md)
 - [UserFeedsAttributes](docs/UserFeedsAttributes.md)
 - [UserFeedsAttributesFeed](docs/UserFeedsAttributesFeed.md)
 - [UserFeedsAttributesInbox](docs/UserFeedsAttributesInbox.md)
 - [UserFeedsResourceObject](docs/UserFeedsResourceObject.md)
 - [UserFeedsSingleResourceDataDocument](docs/UserFeedsSingleResourceDataDocument.md)
 - [UserFeedsUpdateOperationPayload](docs/UserFeedsUpdateOperationPayload.md)
 - [UserFeedsUpdateOperationPayloadData](docs/UserFeedsUpdateOperationPayloadData.md)
 - [UserFeedsUpdateOperationPayloadDataAttributes](docs/UserFeedsUpdateOperationPayloadDataAttributes.md)
 - [UserFeedsUpdateOperationPayloadDataAttributesFeed](docs/UserFeedsUpdateOperationPayloadDataAttributesFeed.md)
 - [UserFeedsUpdateOperationPayloadDataAttributesInbox](docs/UserFeedsUpdateOperationPayloadDataAttributesInbox.md)
 - [UserFeedsUpdateSingleResourceDataDocument](docs/UserFeedsUpdateSingleResourceDataDocument.md)
 - [UserNewReleaseMixesItemsMultiRelationshipDataDocument](docs/UserNewReleaseMixesItemsMultiRelationshipDataDocument.md)
 - [UserNewReleaseMixesItemsMultiRelationshipObject](docs/UserNewReleaseMixesItemsMultiRelationshipObject.md)
 - [UserNewReleaseMixesRelationships](docs/UserNewReleaseMixesRelationships.md)
 - [UserNewReleaseMixesResourceObject](docs/UserNewReleaseMixesResourceObject.md)
 - [UserNewReleaseMixesSingleResourceDataDocument](docs/UserNewReleaseMixesSingleResourceDataDocument.md)
 - [UserOfflineMixesItemsMultiRelationshipDataDocument](docs/UserOfflineMixesItemsMultiRelationshipDataDocument.md)
 - [UserOfflineMixesItemsMultiRelationshipObject](docs/UserOfflineMixesItemsMultiRelationshipObject.md)
 - [UserOfflineMixesRelationships](docs/UserOfflineMixesRelationships.md)
 - [UserOfflineMixesResourceObject](docs/UserOfflineMixesResourceObject.md)
 - [UserOfflineMixesSingleResourceDataDocument](docs/UserOfflineMixesSingleResourceDataDocument.md)
 - [UserPlaybackStatesActivePlayerRelationshipUpdateOperationPayload](docs/UserPlaybackStatesActivePlayerRelationshipUpdateOperationPayload.md)
 - [UserPlaybackStatesActivePlayerRelationshipUpdateOperationPayloadData](docs/UserPlaybackStatesActivePlayerRelationshipUpdateOperationPayloadData.md)
 - [UserPlaybackStatesActivePlayerSingleRelationshipDataDocument](docs/UserPlaybackStatesActivePlayerSingleRelationshipDataDocument.md)
 - [UserPlaybackStatesActivePlayerSingleRelationshipObject](docs/UserPlaybackStatesActivePlayerSingleRelationshipObject.md)
 - [UserPlaybackStatesActivePlayerUpdateResourceIdentifier](docs/UserPlaybackStatesActivePlayerUpdateResourceIdentifier.md)
 - [UserPlaybackStatesActivePlayerUpdateSingleRelationshipDataDocument](docs/UserPlaybackStatesActivePlayerUpdateSingleRelationshipDataDocument.md)
 - [UserPlaybackStatesAttributes](docs/UserPlaybackStatesAttributes.md)
 - [UserPlaybackStatesAvailablePlayersAddMultiRelationshipDataDocument](docs/UserPlaybackStatesAvailablePlayersAddMultiRelationshipDataDocument.md)
 - [UserPlaybackStatesAvailablePlayersAddResourceIdentifier](docs/UserPlaybackStatesAvailablePlayersAddResourceIdentifier.md)
 - [UserPlaybackStatesAvailablePlayersMultiRelationshipDataDocument](docs/UserPlaybackStatesAvailablePlayersMultiRelationshipDataDocument.md)
 - [UserPlaybackStatesAvailablePlayersMultiRelationshipObject](docs/UserPlaybackStatesAvailablePlayersMultiRelationshipObject.md)
 - [UserPlaybackStatesAvailablePlayersRelationshipAddOperationPayload](docs/UserPlaybackStatesAvailablePlayersRelationshipAddOperationPayload.md)
 - [UserPlaybackStatesAvailablePlayersRelationshipOperationPayloadData](docs/UserPlaybackStatesAvailablePlayersRelationshipOperationPayloadData.md)
 - [UserPlaybackStatesAvailablePlayersRelationshipRemoveOperationPayload](docs/UserPlaybackStatesAvailablePlayersRelationshipRemoveOperationPayload.md)
 - [UserPlaybackStatesChangeEventStreamSingleRelationshipDataDocument](docs/UserPlaybackStatesChangeEventStreamSingleRelationshipDataDocument.md)
 - [UserPlaybackStatesChangeEventStreamSingleRelationshipObject](docs/UserPlaybackStatesChangeEventStreamSingleRelationshipObject.md)
 - [UserPlaybackStatesPlayQueueRelationshipUpdateOperationPayload](docs/UserPlaybackStatesPlayQueueRelationshipUpdateOperationPayload.md)
 - [UserPlaybackStatesPlayQueueRelationshipUpdateOperationPayloadData](docs/UserPlaybackStatesPlayQueueRelationshipUpdateOperationPayloadData.md)
 - [UserPlaybackStatesPlayQueueSingleRelationshipDataDocument](docs/UserPlaybackStatesPlayQueueSingleRelationshipDataDocument.md)
 - [UserPlaybackStatesPlayQueueSingleRelationshipObject](docs/UserPlaybackStatesPlayQueueSingleRelationshipObject.md)
 - [UserPlaybackStatesPlayQueueUpdateResourceIdentifier](docs/UserPlaybackStatesPlayQueueUpdateResourceIdentifier.md)
 - [UserPlaybackStatesPlayQueueUpdateSingleRelationshipDataDocument](docs/UserPlaybackStatesPlayQueueUpdateSingleRelationshipDataDocument.md)
 - [UserPlaybackStatesRelationships](docs/UserPlaybackStatesRelationships.md)
 - [UserPlaybackStatesResourceObject](docs/UserPlaybackStatesResourceObject.md)
 - [UserPlaybackStatesSingleResourceDataDocument](docs/UserPlaybackStatesSingleResourceDataDocument.md)
 - [UserPlaybackStatesUpdateOperationPayload](docs/UserPlaybackStatesUpdateOperationPayload.md)
 - [UserPlaybackStatesUpdateOperationPayloadData](docs/UserPlaybackStatesUpdateOperationPayloadData.md)
 - [UserPlaybackStatesUpdateOperationPayloadDataAttributes](docs/UserPlaybackStatesUpdateOperationPayloadDataAttributes.md)
 - [UserPlaybackStatesUpdateSingleResourceDataDocument](docs/UserPlaybackStatesUpdateSingleResourceDataDocument.md)
 - [UserRecommendationBlocksArtistsAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserRecommendationBlocksArtistsAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserRecommendationBlocksArtistsAddMultiDataRelationshipWithResponse409ResponseBodyErrorsInner](docs/UserRecommendationBlocksArtistsAddMultiDataRelationshipWithResponse409ResponseBodyErrorsInner.md)
 - [UserRecommendationBlocksArtistsAddMultiRelationshipDataDocument](docs/UserRecommendationBlocksArtistsAddMultiRelationshipDataDocument.md)
 - [UserRecommendationBlocksArtistsAddResourceIdentifier](docs/UserRecommendationBlocksArtistsAddResourceIdentifier.md)
 - [UserRecommendationBlocksArtistsMultiRelationshipDataDocument](docs/UserRecommendationBlocksArtistsMultiRelationshipDataDocument.md)
 - [UserRecommendationBlocksArtistsMultiRelationshipObject](docs/UserRecommendationBlocksArtistsMultiRelationshipObject.md)
 - [UserRecommendationBlocksArtistsRelationshipAddOperationPayload](docs/UserRecommendationBlocksArtistsRelationshipAddOperationPayload.md)
 - [UserRecommendationBlocksArtistsRelationshipAddOperationPayloadData](docs/UserRecommendationBlocksArtistsRelationshipAddOperationPayloadData.md)
 - [UserRecommendationBlocksArtistsRelationshipRemoveOperationPayload](docs/UserRecommendationBlocksArtistsRelationshipRemoveOperationPayload.md)
 - [UserRecommendationBlocksArtistsRelationshipRemoveOperationPayloadData](docs/UserRecommendationBlocksArtistsRelationshipRemoveOperationPayloadData.md)
 - [UserRecommendationBlocksArtistsResourceIdentifier](docs/UserRecommendationBlocksArtistsResourceIdentifier.md)
 - [UserRecommendationBlocksArtistsResourceIdentifierMeta](docs/UserRecommendationBlocksArtistsResourceIdentifierMeta.md)
 - [UserRecommendationBlocksOwnersMultiRelationshipDataDocument](docs/UserRecommendationBlocksOwnersMultiRelationshipDataDocument.md)
 - [UserRecommendationBlocksOwnersMultiRelationshipObject](docs/UserRecommendationBlocksOwnersMultiRelationshipObject.md)
 - [UserRecommendationBlocksRelationships](docs/UserRecommendationBlocksRelationships.md)
 - [UserRecommendationBlocksResourceObject](docs/UserRecommendationBlocksResourceObject.md)
 - [UserRecommendationBlocksSingleResourceDataDocument](docs/UserRecommendationBlocksSingleResourceDataDocument.md)
 - [UserRecommendationBlocksTracksAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserRecommendationBlocksTracksAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserRecommendationBlocksTracksAddMultiRelationshipDataDocument](docs/UserRecommendationBlocksTracksAddMultiRelationshipDataDocument.md)
 - [UserRecommendationBlocksTracksAddResourceIdentifier](docs/UserRecommendationBlocksTracksAddResourceIdentifier.md)
 - [UserRecommendationBlocksTracksMultiRelationshipDataDocument](docs/UserRecommendationBlocksTracksMultiRelationshipDataDocument.md)
 - [UserRecommendationBlocksTracksMultiRelationshipObject](docs/UserRecommendationBlocksTracksMultiRelationshipObject.md)
 - [UserRecommendationBlocksTracksRelationshipAddOperationPayload](docs/UserRecommendationBlocksTracksRelationshipAddOperationPayload.md)
 - [UserRecommendationBlocksTracksRelationshipAddOperationPayloadData](docs/UserRecommendationBlocksTracksRelationshipAddOperationPayloadData.md)
 - [UserRecommendationBlocksTracksRelationshipRemoveOperationPayload](docs/UserRecommendationBlocksTracksRelationshipRemoveOperationPayload.md)
 - [UserRecommendationBlocksTracksRelationshipRemoveOperationPayloadData](docs/UserRecommendationBlocksTracksRelationshipRemoveOperationPayloadData.md)
 - [UserRecommendationBlocksTracksResourceIdentifier](docs/UserRecommendationBlocksTracksResourceIdentifier.md)
 - [UserRecommendationBlocksTracksResourceIdentifierMeta](docs/UserRecommendationBlocksTracksResourceIdentifierMeta.md)
 - [UserRecommendationBlocksVideosAddMultiDataRelationshipWithResponse409ResponseBody](docs/UserRecommendationBlocksVideosAddMultiDataRelationshipWithResponse409ResponseBody.md)
 - [UserRecommendationBlocksVideosAddMultiRelationshipDataDocument](docs/UserRecommendationBlocksVideosAddMultiRelationshipDataDocument.md)
 - [UserRecommendationBlocksVideosAddResourceIdentifier](docs/UserRecommendationBlocksVideosAddResourceIdentifier.md)
 - [UserRecommendationBlocksVideosMultiRelationshipDataDocument](docs/UserRecommendationBlocksVideosMultiRelationshipDataDocument.md)
 - [UserRecommendationBlocksVideosMultiRelationshipObject](docs/UserRecommendationBlocksVideosMultiRelationshipObject.md)
 - [UserRecommendationBlocksVideosRelationshipAddOperationPayload](docs/UserRecommendationBlocksVideosRelationshipAddOperationPayload.md)
 - [UserRecommendationBlocksVideosRelationshipAddOperationPayloadData](docs/UserRecommendationBlocksVideosRelationshipAddOperationPayloadData.md)
 - [UserRecommendationBlocksVideosRelationshipRemoveOperationPayload](docs/UserRecommendationBlocksVideosRelationshipRemoveOperationPayload.md)
 - [UserRecommendationBlocksVideosRelationshipRemoveOperationPayloadData](docs/UserRecommendationBlocksVideosRelationshipRemoveOperationPayloadData.md)
 - [UserRecommendationBlocksVideosResourceIdentifier](docs/UserRecommendationBlocksVideosResourceIdentifier.md)
 - [UserRecommendationBlocksVideosResourceIdentifierMeta](docs/UserRecommendationBlocksVideosResourceIdentifierMeta.md)
 - [UserReportsAttributes](docs/UserReportsAttributes.md)
 - [UserReportsCreateOperationPayload](docs/UserReportsCreateOperationPayload.md)
 - [UserReportsCreateOperationPayloadData](docs/UserReportsCreateOperationPayloadData.md)
 - [UserReportsCreateOperationPayloadDataAttributes](docs/UserReportsCreateOperationPayloadDataAttributes.md)
 - [UserReportsCreateOperationPayloadDataRelationships](docs/UserReportsCreateOperationPayloadDataRelationships.md)
 - [UserReportsCreateOperationPayloadDataRelationshipsReportedResources](docs/UserReportsCreateOperationPayloadDataRelationshipsReportedResources.md)
 - [UserReportsCreateOperationPayloadDataRelationshipsReportedResourcesData](docs/UserReportsCreateOperationPayloadDataRelationshipsReportedResourcesData.md)
 - [UserReportsCreateResource403ResponseBody](docs/UserReportsCreateResource403ResponseBody.md)
 - [UserReportsCreateResource403ResponseBodyErrorsInner](docs/UserReportsCreateResource403ResponseBodyErrorsInner.md)
 - [UserReportsCreateSingleResourceDataDocument](docs/UserReportsCreateSingleResourceDataDocument.md)
 - [UserReportsResourceObject](docs/UserReportsResourceObject.md)
 - [UserRewindsAttributes](docs/UserRewindsAttributes.md)
 - [UserRewindsResourceObject](docs/UserRewindsResourceObject.md)
 - [UserSubscriptionPriceChangesAttributes](docs/UserSubscriptionPriceChangesAttributes.md)
 - [UserSubscriptionPriceChangesDecisionSingleRelationshipDataDocument](docs/UserSubscriptionPriceChangesDecisionSingleRelationshipDataDocument.md)
 - [UserSubscriptionPriceChangesDecisionSingleRelationshipObject](docs/UserSubscriptionPriceChangesDecisionSingleRelationshipObject.md)
 - [UserSubscriptionPriceChangesMultiResourceDataDocument](docs/UserSubscriptionPriceChangesMultiResourceDataDocument.md)
 - [UserSubscriptionPriceChangesRelationships](docs/UserSubscriptionPriceChangesRelationships.md)
 - [UserSubscriptionPriceChangesResourceObject](docs/UserSubscriptionPriceChangesResourceObject.md)
 - [UsersArtistSingleRelationshipDataDocument](docs/UsersArtistSingleRelationshipDataDocument.md)
 - [UsersArtistSingleRelationshipObject](docs/UsersArtistSingleRelationshipObject.md)
 - [UsersAttributes](docs/UsersAttributes.md)
 - [UsersRelationships](docs/UsersRelationships.md)
 - [UsersResourceObject](docs/UsersResourceObject.md)
 - [UsersSingleResourceDataDocument](docs/UsersSingleResourceDataDocument.md)
 - [Variation](docs/Variation.md)
 - [VideoManifestsAttributes](docs/VideoManifestsAttributes.md)
 - [VideoManifestsReadById403ResponseBody](docs/VideoManifestsReadById403ResponseBody.md)
 - [VideoManifestsReadById404ResponseBody](docs/VideoManifestsReadById404ResponseBody.md)
 - [VideoManifestsResourceObject](docs/VideoManifestsResourceObject.md)
 - [VideoManifestsSingleResourceDataDocument](docs/VideoManifestsSingleResourceDataDocument.md)
 - [VideosAlbumsMultiRelationshipDataDocument](docs/VideosAlbumsMultiRelationshipDataDocument.md)
 - [VideosAlbumsMultiRelationshipObject](docs/VideosAlbumsMultiRelationshipObject.md)
 - [VideosAlbumsResourceIdentifier](docs/VideosAlbumsResourceIdentifier.md)
 - [VideosAlbumsResourceIdentifierMeta](docs/VideosAlbumsResourceIdentifierMeta.md)
 - [VideosArtistsMultiRelationshipDataDocument](docs/VideosArtistsMultiRelationshipDataDocument.md)
 - [VideosArtistsMultiRelationshipObject](docs/VideosArtistsMultiRelationshipObject.md)
 - [VideosAttributes](docs/VideosAttributes.md)
 - [VideosCreditsMultiRelationshipDataDocument](docs/VideosCreditsMultiRelationshipDataDocument.md)
 - [VideosCreditsMultiRelationshipObject](docs/VideosCreditsMultiRelationshipObject.md)
 - [VideosMultiResourceDataDocument](docs/VideosMultiResourceDataDocument.md)
 - [VideosProvidersMultiRelationshipDataDocument](docs/VideosProvidersMultiRelationshipDataDocument.md)
 - [VideosProvidersMultiRelationshipObject](docs/VideosProvidersMultiRelationshipObject.md)
 - [VideosRelationships](docs/VideosRelationships.md)
 - [VideosReplacementResourceIdentifier](docs/VideosReplacementResourceIdentifier.md)
 - [VideosReplacementResourceIdentifierMeta](docs/VideosReplacementResourceIdentifierMeta.md)
 - [VideosReplacementSingleRelationshipDataDocument](docs/VideosReplacementSingleRelationshipDataDocument.md)
 - [VideosReplacementSingleRelationshipObject](docs/VideosReplacementSingleRelationshipObject.md)
 - [VideosResourceObject](docs/VideosResourceObject.md)
 - [VideosSimilarVideosMultiRelationshipDataDocument](docs/VideosSimilarVideosMultiRelationshipDataDocument.md)
 - [VideosSimilarVideosMultiRelationshipObject](docs/VideosSimilarVideosMultiRelationshipObject.md)
 - [VideosSimilarVideosResourceIdentifier](docs/VideosSimilarVideosResourceIdentifier.md)
 - [VideosSimilarVideosResourceIdentifierMeta](docs/VideosSimilarVideosResourceIdentifierMeta.md)
 - [VideosSingleResourceDataDocument](docs/VideosSingleResourceDataDocument.md)
 - [VideosSuggestedVideosMultiRelationshipDataDocument](docs/VideosSuggestedVideosMultiRelationshipDataDocument.md)
 - [VideosSuggestedVideosMultiRelationshipObject](docs/VideosSuggestedVideosMultiRelationshipObject.md)
 - [VideosSuggestedVideosResourceIdentifier](docs/VideosSuggestedVideosResourceIdentifier.md)
 - [VideosSuggestedVideosResourceIdentifierMeta](docs/VideosSuggestedVideosResourceIdentifierMeta.md)
 - [VideosThumbnailArtMultiRelationshipDataDocument](docs/VideosThumbnailArtMultiRelationshipDataDocument.md)
 - [VideosThumbnailArtMultiRelationshipObject](docs/VideosThumbnailArtMultiRelationshipObject.md)
 - [VideosUsageRulesSingleRelationshipDataDocument](docs/VideosUsageRulesSingleRelationshipDataDocument.md)
 - [VideosUsageRulesSingleRelationshipObject](docs/VideosUsageRulesSingleRelationshipObject.md)
 - [ViewerContextsAttributes](docs/ViewerContextsAttributes.md)
 - [ViewerContextsCommentsMultiRelationshipDataDocument](docs/ViewerContextsCommentsMultiRelationshipDataDocument.md)
 - [ViewerContextsCommentsMultiRelationshipObject](docs/ViewerContextsCommentsMultiRelationshipObject.md)
 - [ViewerContextsMultiResourceDataDocument](docs/ViewerContextsMultiResourceDataDocument.md)
 - [ViewerContextsReactionsMultiRelationshipDataDocument](docs/ViewerContextsReactionsMultiRelationshipDataDocument.md)
 - [ViewerContextsReactionsMultiRelationshipObject](docs/ViewerContextsReactionsMultiRelationshipObject.md)
 - [ViewerContextsRelationships](docs/ViewerContextsRelationships.md)
 - [ViewerContextsResourceObject](docs/ViewerContextsResourceObject.md)
 - [ViewerContextsSingleResourceDataDocument](docs/ViewerContextsSingleResourceDataDocument.md)
 - [ViewerContextsSubjectResourceIdentifier](docs/ViewerContextsSubjectResourceIdentifier.md)
 - [ViewerContextsSubjectResourceIdentifierMeta](docs/ViewerContextsSubjectResourceIdentifierMeta.md)
 - [ViewerContextsSubjectSingleRelationshipDataDocument](docs/ViewerContextsSubjectSingleRelationshipDataDocument.md)
 - [ViewerContextsSubjectSingleRelationshipObject](docs/ViewerContextsSubjectSingleRelationshipObject.md)
 - [ViewerContextsViewerSingleRelationshipDataDocument](docs/ViewerContextsViewerSingleRelationshipDataDocument.md)
 - [ViewerContextsViewerSingleRelationshipObject](docs/ViewerContextsViewerSingleRelationshipObject.md)
 - [Waveform](docs/Waveform.md)


<a id="documentation-for-authorization"></a>
## Documentation For Authorization


Authentication schemes defined for the API:
<a id="Authorization_Code_PKCE"></a>
### Authorization_Code_PKCE

- **Type**: OAuth
- **Flow**: accessCode
- **Authorization URL**: https://login.tidal.com/authorize
- **Scopes**: 
 - **collection.read**: Read access to a user's \"My Collection\".
 - **collection.write**: Write access to a user's \"My Collection\".
 - **entitlements.read**: Read access to what functionality a user is entitled to access on TIDAL, such as whether they can stream music, use DJ add-ons and similar.
 - **playback**: Required to play media content and control playback.
 - **playlists.read**: Required to list playlists created by a user.
 - **playlists.write**: Write access to a user's playlists.
 - **r_usr**: Read access to all end user data
 - **recommendations.read**: Read access to a user’s personal recommendations.
 - **search.read**: Required to read personalized search results.
 - **search.write**: Required to update personalized search results, e.g. delete search history.
 - **switch_client**: Switch Client
 - **user.read**: Read access to a user's account information, such as country and email address.
 - **w_usr**: Write user

<a id="Client_Credentials"></a>
### Client_Credentials

- **Type**: OAuth
- **Flow**: application
- **Authorization URL**: 
- **Scopes**: N/A


# How do I migrate from the Swift 5 generator to the swift 6 generator?

https://openapi-generator.tech/docs/faq-generators#how-do-i-migrate-from-the-swift-5-generator-to-the-swift-6-generator

### How do I implement bearer token authentication with URLSession on the Swift 5 API client?

https://openapi-generator.tech/docs/faq-generators#how-do-i-implement-bearer-token-authentication-with-urlsession-on-the-swift-5-api-client

## Author



