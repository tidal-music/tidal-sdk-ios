# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- A playback info 404 with the generic `NOT_FOUND` error code maps to `PENotAllowed`, the same as `CONTENT_NOT_FOUND`. Before, it mapped to `EUnexpected` (Player)

## [0.19.0] - 2026-12-11

### Added
- `catalogSubscriptionProducts` resource and `CatalogSubscriptionProductsAPI`, with a `priceConfigurations` relationship (TidalAPI)
- `editorialPromotions` resource and `EditorialPromotionsAPI`, with `subject` and `coverArt` relationships (TidalAPI)
- `userRewinds` resource type (TidalAPI)
- `track` relationship on `trackSourceFiles` and `comment` relationship on `userFeedItems` (TidalAPI)
- Optional `replaceMedia` parameter on comment, track source file and track relationship endpoints (TidalAPI)
- Optional `countryCode` parameter on `priceConfigurations` endpoints (TidalAPI)

### Changed
- `PriceConfigurationsAttributes` now has `billing` (`PriceBilling`: one-time or recurring), `countryCode` and `taxIncluded`, and `currency` is now an ISO 4217 `String` instead of an enum (TidalAPI)
- Generated API code using spec version 2026.12.10.1 (TidalAPI)

## [0.18.0] - 2026-12-03

### Added
- `hasRequiredMerchScopes` attribute on `studioHomeMerchTiles`, so clients can tell a seller who must reconnect Square apart from a connected seller with no items (TidalAPI)
- `TABS` preview layout on `dynamicModules`, and `dynamicModules` as a dynamic module item type (TidalAPI)
- `FOLDER_JOINED` user feed activity (`UserFeedItemFolderJoinedDetails`), with `folders` as a user feed item subject (TidalAPI)
- `PARTNER_TIDAL_CONNECT` scope (TidalAPI)
- Typed error response bodies for most create, update, delete and relationship operations, and a typed `code` on atomic operation errors (TidalAPI)

### Changed
- `SHORTCUT` preview layout on `dynamicModules` renamed to `COMPACT` (TidalAPI)
- `AlbumsAttributes.barcodeId` and `TracksAttributes.isrc` default to `nil` and are omitted when encoding a `nil` value (TidalAPI)
- Generated API code using spec version 2026.12.02.5 (TidalAPI)

### Removed
- `ownerAgeRestricted` attribute on `artists`; use `ownerAgeRestriction` instead (TidalAPI)

## [0.17.0] - 2026-11-30

### Added
- `location` relationship on `albums` and `folders`, including on `AlbumsCreateOperation` and `FoldersCreateOperation` payloads, so new albums and folders can be placed in a folder on creation (TidalAPI)
- Typed 400 error bodies for folder create, update, and delete (TidalAPI)

### Changed
- Generated API code using spec version 1.10.277 (TidalAPI)

## [0.16.0] - 2026-11-26

### Added
- `ownerAgeRestricted` and `ownerAgeRestriction` (`MINOR`, `NO_BIRTHDAY`) attributes on `artists`, so clients can tell when an artist profile's owner is age-restricted (TidalAPI)
- `numberOfChildren` attribute on `folders` (TidalAPI)
- `followers` on `ArtistStreamsStatisticsSeriesPoint` (TidalAPI)

### Changed
- Resource objects' `type` is now a per-resource `ModelType` enum (e.g. `ArtistsResourceObject.ModelType.artists`) instead of a `String` (TidalAPI)
- Relationships on resource objects now use new `*RelationshipObject` types (`data` and `links`) instead of `*RelationshipDataDocument`; the data documents returned by relationship endpoints are unchanged (TidalAPI)
- `SavedSharesCreateResource403ResponseBody` and `SavedSharesCreateResource429ResponseBody` now reuse the shared `ResourceGrantsCreateResource*ResponseBodyErrorsInner` error types (TidalAPI)
- Generated API code using spec version 1.10.272 (TidalAPI)

### Removed
- `shares` relationship on `folders` and its `GET /folders/{id}/relationships/shares` endpoint; `folders` can no longer be passed as a shared resource when creating a share (TidalAPI)
- `PATCH /resourceGrantInvitations/{id}` endpoint and its `ResourceGrantInvitationsUpdateOperationPayload*` models (TidalAPI)
- `SavedSharesCreateResource403ResponseBodyErrorsInner` and `SavedSharesCreateResource429ResponseBodyErrorsInner` models (TidalAPI)

## [0.15.3] - 2026-11-24

### Added
- Required `contentCounts` attribute (`albums`, `folders`) on `studioHomeMusicTiles`, with the totals of the user's uploads at every folder level (TidalAPI)
- `filter[requiredAccessTier][satisfiedBy]` parameter on the `scopes` endpoint (TidalAPI)

### Changed
- `filter[requiredAccessTier]` on the `scopes` endpoint is now optional (TidalAPI)
- Generated API code using spec version 1.10.260 (TidalAPI)

## [0.15.2] - 2026-11-18

### Added
- `squareConnection` relationship on `studioHomeMerchTiles`, with its `/relationships/squareConnection` endpoint and `include=squareConnection`, so the merch tile can carry the seller's Square connection status (TidalAPI)
- `ITEMS` capability name for `squareConnections` capabilities (TidalAPI)
- Optional `shareCode` parameter on the `folderItems` and `folders` endpoints (TidalAPI)

### Changed
- Generated API code using spec version 1.10.257 (TidalAPI)

## [0.15.1] - 2026-11-18

### Changed
- Generated API code using spec version 1.10.255, adding an `items` relationship and `/relationships/items` endpoint to `studioHomeMusicTiles` and `studioHomeInsightTiles` (TidalAPI)

## [0.15.0] - 2026-11-16

### Added
- Studio Home tile resources (`studioHomeMerchTiles`, `studioHomeMusicTiles`, `studioHomeInsightTiles`, `studioHomeEventTiles`) and their read endpoints, so Studio Home modules can link a tile. The merch tile carries `requiredTerms` and an `items` relationship to `squareItems` (TidalAPI)

### Changed
- Generated API code using spec version 1.10.254 (TidalAPI)

## [0.14.2] - 2026-11-13

### Changed
- Generated API code using spec version 1.10.245, including `numberOfFollowing` on artists and resource grant invitations (TidalAPI)
- Generate unknown enum values and unknown resource types as `unknownDefaultOpenApi` instead of failing the whole response. Takes effect with the next API regeneration; exhaustive `switch` statements over generated enums and `IncludedInner` then need a new case (TidalAPI)

## [0.14.1] - 2026-11-11

### Fixed
- Keep JSON request bytes stable across idempotent retries (TidalAPI)

## [0.14.0] - 2026-11-10

### Added
- Optional `shareCode` on `MediaProduct`, sent with the track manifest request so a shared upload plays before the recipient saves it (Player)

## [0.13.1] - 2026-11-09

### Changed
- Generated API code using spec version 1.10.239 (TidalAPI)

## [0.13.0] - 2026-11-05

### Added
- Comment summaries and reaction summaries endpoints and models, plus related relationships on comments and track source files (TidalAPI)

### Changed
- Generated API code using spec version 1.10.224 (TidalAPI)

### Removed
- `CurrentUserReaction`, `ReactionStats`, and `ReactionsMultiResourceDataDocumentMeta` models, superseded by reaction summaries (TidalAPI)
- `parentComment` relationship from comment creation payload (TidalAPI)

## [0.12.19] - 2026-11-03

### Changed
- Generated API code using spec version 1.10.218 (TidalAPI)

## [0.12.18] - 2026-10-28

### Changed
- Generated API code using spec version 1.10.217, including optional Square item publication during creation and folder subject sharing settings (TidalAPI)

## [0.12.17] - 2026-10-28

### Changed
- Generated API code using spec version 1.10.214, including artwork libraries and resource sharing settings (TidalAPI)

## [0.12.16] - 2026-10-27

### Fixed
- Preserve quoted media-type parameters so atomic Square item creation is accepted by the API (TidalAPI)

## [0.12.15] - 2026-10-26

### Changed
- Generated API code using spec version 1.10.209, including Square variation artwork relationships (TidalAPI)

## [0.12.14] - 2026-10-26

### Changed
- Generated API code using spec version 1.10.207 (TidalAPI)

### Fixed
- Handle artwork files without dimensions when selecting artwork for offline collections and downloads (Offliner)

## [0.12.13] - 2026-10-26

### Changed
- Generated API code using spec version 1.10.207 (TidalAPI)

## [0.12.12] - 2026-10-20

### Changed
- Generated API code using spec version 1.10.193 (TidalAPI)

## [0.12.11] - 2026-10-20

### Changed
- Generated API code (TidalAPI)

## [0.12.10] - 2026-10-16

### Changed
- Generated API code using spec version 1.10.182 (TidalAPI)

## [0.12.9] - 2026-10-14

### Changed
- Generated API code (TidalAPI)

## [0.12.8] - 2026-10-01

### Changed
- Expand token repository resilience tests for rate limits, concurrent refreshes, persistence errors, and transient failures (AuthTests)
- Generated API code (TidalAPI)

## [0.12.7] - 2026-09-16

### Changed
- Generated API code (TidalAPI)

### Fixed
- Adapt relationship wiring to the regenerated TidalAPI relationship types so the module compiles again (Offliner)

## [0.12.6] - 2026-08-24

### Changed
- Resolve collection download state from the backend inventory instead of local polling; the stream emits the local state first and then a backend-corrected state when reachable (Offliner)
- Generated API code (TidalAPI)

## [0.12.5] - 2026-08-21

### Changed
- Generated API code using spec version 1.10.105 (TidalAPI)

## [0.12.4] - 2026-08-11

### Added
- Offliner test scheme and test plan (Offliner)

### Changed
- Generated API code (TidalAPI)

## [0.12.3] - 2026-08-06

### Changed
- Generated API code using spec version 1.10.89 (TidalAPI)

## [0.12.2] - 2026-08-05

### Changed
- Search in offline collections
- Do not allow concurrent tasks on one offline-item

### Fixed
- Update Offliner to the regenerated TidalAPI types so the module compiles again (Offliner)


## [0.12.1] - 2026-08-03

### Changed
- Generated API code using spec version 1.10.80 (TidalAPI)

### Fixed
- Update Offliner to the regenerated TidalAPI types so the module compiles again (Offliner)

## [0.12.0] - 2026-07-30

### Changed
- Speed up offline collection enumeration (~15s → <1s for a ~2300-track playlist): bookmarks are resolved in bulk outside the database queue, created with embedded path resource keys for fast verification, and renewed in batched SQL writes (Offliner)
- Media and license files are now verified at playback time instead of while browsing; a missing file keeps the item listed but `OfflineItemProvider.get` returns `nil` and schedules a redownload (Offliner)

### Removed
- `OfflineMediaItem.mediaURL` and `OfflineMediaItem.licenseURL` — playback URLs are resolved internally through the Player integration (Offliner)

## [0.11.29] - 2026-07-27

### Fixed
- Resolve Dolby Atmos tracks to the E-AC-3 codec so downloaded and streamed Atmos plays back; `AudioCodec(from:mode:)` previously returned `nil` for `DOLBY_ATMOS` (Player)

## [0.11.28] - 2026-07-17

### Changed
- Generated API code using spec version 1.10.65 (TidalAPI)

## [0.11.27] - 2026-07-16

### Changed
- Generated API code using spec version 1.10.62 (TidalAPI)

## [0.11.26] - 2026-07-06

### Changed
- Generated API code using spec version 1.10.54 (TidalAPI)

## [0.11.25] - 2026-07-01

### Added
- `Player.setAudioOutputDevice(uniqueID:)` to pin audio output to a specific Core Audio device for bit-perfect/exclusive playback on macOS (Player)

### Changed
- Generated API code using spec version 1.10.51 (TidalAPI)
- Declare unhandled package files (`TidalAPI` generated docs/config, module READMEs, EventProducer seed `.sqlite`) as `exclude:` so `swift build` no longer warns (Build)
- Migrate Player tests from XCTest to Swift Testing and stabilize shared-state test execution (PlayerTests)

### Fixed
- Fix Offliner license continuation race (Offliner)
- Fix CI simulator destination (CI)

## [0.11.24] - 2026-06-23

### Changed
- Generated API code (TidalAPI)
- Stop printing HTTP error response bodies (TidalAPI)

## [0.11.23] - 2026-06-12

### Added
- Add sorting options for offline collection items (Offliner)
- Stream collection download state (Offliner)

### Fixed
- Fix Offliner build broken by regenerated TidalAPI argument order (Offliner)

### Changed
- Generated API code (TidalAPI)
- Bump CI to Xcode 26.2 on macOS 15 (CI)

## [0.11.22] - 2026-06-03

### Fixed
- Fix race in `LoginRepository.deviceLoginPollHelper` (Auth)
- Fix AVContentKeySession DRM crash by retaining session in async response (Player)

## [0.11.21] - 2026-05-18

### Changed
- Generated API code using spec version 1.10.3 (TidalAPI)

## [0.11.20] - 2026-05-11

### Changed
- Generated API code using spec version 1.9.3 (TidalAPI)

## [0.11.19] - 2026-05-07

### Added
- Stream-based `getOfflineCollection(collectionType:resourceId:)` and `getOfflineCollections(collectionType:cursor:)` that emit local data first, then merge in pending collections fetched from the backend offline inventory (Offliner)
- `OfflineCollectionState` (`.pending`, `.stored`) and `addedAt: Date` field on `OfflineCollection` (Offliner)

## [0.11.18] - 2026-05-06

### Changed
- Generated API code using spec version 1.8.0 (TidalAPI)

## [0.11.17] - 2026-05-04

### Added
- Add per-track backgroundColorHex to OfflineMediaItem.TrackMetadata (Offliner)

### Changed
- Generated API code using spec version 1.7.0 (TidalAPI)

## [0.11.16] - 2026-04-28

### Added
- Add fade-out support to pause for sleep timer (Player)

## [0.11.15] - 2026-04-27

### Changed
- Generated API code using spec version 1.6.2 (TidalAPI)

### Fixed
- Replace collectionResourceId with "me" when storing or removing userCollectionTracks items (Offliner)

## [0.11.14] - 2026-04-16

### Fixed
- Fix downloaded videos not playing when crossfade was enabled (Player)

### Changed
- Generated API code using spec version 1.5.2 (TidalAPI)

## [0.11.13] - 2026-04-14

### Changed
- Unify userCollectionTracks into OfflineCollectionType and introduce ResourceId enum for all Offliner public API resourceId parameters (Offliner)

## [0.11.12] - 2026-04-14

### Changed
- Generated API code using spec version 1.5.0 (TidalAPI)

## [0.11.11] - 2026-04-10

### Changed
- Migrate video playback info to videoManifests endpoint (Player)
- Simplify StoreUserCollectionTracksTask to use resourceId instead of included object (Offliner)
- Generated API code using spec version 1.4.17 (TidalAPI)

## [0.11.10] - 2026-04-07

### Added
- ProviderOwners API endpoints (TidalAPI)

### Fixed
- Offline content playback by attaching external players (Player)

### Changed
- Generated API code using spec version 1.4.15 (TidalAPI)
- Add filter-based endpoint to UserRecommendations API (TidalAPI)
- Extend UserRecommendations, Terms, and ArtistClaims models with new attributes and relationships (TidalAPI)

## [0.11.9] - 2026-03-26

### Changed
- Generated API code using spec version 1.4.11 (TidalAPI)
- Acquire DRM license before starting media download (Offliner)
- Select largest artwork file by area (Offliner)
- Cache certificate per app session in LicenseDownloader (Offliner)
- Use OSLog for background download session debugging (Offliner)
- Improve TaskRunner resilience and concurrency (Offliner)
- Remove AirPlay/CarPlay check from CrossfadingPlayerWrapper canPlay (Player)

### Fixed
- Delete files of failed and cancelled downloads (Offliner)
- Handle per-item deserialization failures gracefully (Offliner)

## [0.11.8] - 2026-03-19

### Added
- Add crossfade support (Player)
- Add video download support and dedicated task handlers (Offliner)
- Add USER_COLLECTION_TRACKS support (Offliner)
- Add background URL session event handling & restructure task state management (Offliner)
- Add Hashable conformance to OfflineCollection (Offliner)
- Cache artwork background color from visual metadata (Offliner)
- Use cursor for incremental task fetching (Offliner)
- Add stage base path for OpenAPI endpoint (TidalAPI)

### Changed
- Generated API code using spec version 1.4.4 (TidalAPI)

### Fixed
- Fix offline video playback failing with error 15:1 (Player)
- Send correct Authorization header

### Removed
- Remove content caching mechanism (Player)
- Remove unused feature flags from AVQueuePlayerWrapper (Player)

## [0.11.7] - 2026-03-03

### Changed
- Generated API code using spec version 1.2.1 (TidalAPI)

## [0.11.6] - 2026-02-21

### Changed
- Generated API code using spec version 1.1.51 (TidalAPI)

## [0.11.5] - 2026-02-19

### Changed
- Generated API code using spec version 1.1.39 (TidalAPI)

## [0.11.4] - 2026-02-19

### Changed
- Generated API code using spec version 1.1.36 (TidalAPI)

## [0.11.2] - 2026-02-12

## [0.11.3] - 2026-02-13

### Changed
- Generated API code using spec version 1.1.32 (TidalAPI)


### Changed
- Generated API code using spec version 1.1.19 (TidalAPI)

## [0.11.1] - 2026-02-11

### Added
- Added `PreviewReason` enum to indicate why a track is being played as a preview (Player)
- Added `previewReason` field to `PlaybackContext` to expose preview reason information from Track Manifests API, enabling apps to distinguish between subscription-required previews, purchase-required previews, and higher-tier-required previews (Player)

## [0.11.0] - 2026-02-10

### Changed
- Generated API code using spec version 1.1.11 (TidalAPI)

## [0.10.13] - 2026-01-22

### Changed
- Generated API code using spec version 1.0.47 (TidalAPI)

## [0.10.12] - 2026-01-20

### Changed
- Generated API code using spec version 1.0.41 (TidalAPI)

## [0.10.11] - 2026-01-19

### Changed
- Generated API code using spec version 1.0.37 (TidalAPI)

### Fixed
- Fixed version comparison to use semantic versioning (Player)
- Skip DRM license loader on iOS Simulator to avoid AVContentKeySession errors in test environments (Player)

## [0.10.10] - 2026-01-14

### Fixed
- Fixed offline playback validation for HLS tracks downloaded via new playback endpoints. Tracks were incorrectly reported as valid when missing DRM licenses, causing AVPlayer error -1002 (Player)

## [0.10.9] - 2025-12-11

### Added
- New `playbackQualityChanged` callback in PlayerListener that fires when playback quality changes during adaptive bitrate streaming, allowing apps to update UI without triggering heavy operations (Player)

## [0.10.8] - 2025-12-11

### Changed
- Generated API code using spec version 1.0.26 (TidalAPI)

## [0.10.7] - 2025-12-10

### Changed
- Generated API code using spec version 1.0.23 (TidalAPI)

## [0.10.6] - 2025-12-09

### Changed
- Generated API code using spec version 1.0.21 (TidalAPI)

## [0.10.5] - 2025-12-07

### Changed
- Generated API code using spec version 1.0.16 (TidalAPI)

## [0.10.4] - 2025-12-05

### Changed
- Generated API code using spec version 1.0.14 (TidalAPI)

## [0.10.3] - 2025-12-04

### Changed
- Generated API code using spec version 1.0.9 (TidalAPI)

## [0.10.2] - 2025-12-03

### Changed
- Generated API code using spec version 1.0.7 (TidalAPI)

## [0.10.1] - 2025-11-28

### Changed
- Generated API code using spec version 1.0.7 (TidalAPI)

## [0.10.0] - 2025-11-27

### Added
- OfflineEngine download cancellation support with `cancelOffline()` method for stopping in-progress downloads (Player)
- Thread-safe cancellation using atomic flags to prevent race conditions in OfflineEngine (Player)
- Automatic cleanup of partial download files (media and license) when OfflineEngine cancellation occurs (Player)

### Changed
- Generated API code using spec version 1.0.6 (TidalAPI)
- Disabled HTTP request retries for unsafe methods (POST, PUT, PATCH) to prevent unpredictable consequences (TidalAPI)

## [0.9.5] - 2025-11-24

### Changed
- Generated API code using spec version 1.0.4 (TidalAPI)
- Output audiomode when playing from trackManifests endpoint (Player)

## [0.9.2] - 2025-11-18

### Changed
- Fix crash related to data race when unloading player (Player)

## [0.9.1] - 2025-11-18

### Changed
- Handle error codes from new backend playback endpoints.

## [0.9.0] - 2025-11-17

### Changed
- Moved retry infrastructure (backoff policies and error managers) from Player to Common module for shared use across modules (Common)

## [0.8.0] - 2025-10-23

### Added
- Enhanced offline download error handling with detailed OfflineError types for better client-side error recovery and retry strategies (Player)
- Full support for adaptive streaming with format variant monitoring - surfacing audio quality changes, sample rates, and bit depths observed during AVPlayer ABR switches (Player)
- Added adaptive playback tracking to PlaybackStatistics with format variant metadata and quality change events (Player)

### Changed
- OfflineEngineListener.offliningFailed() now includes an OfflineError parameter providing detailed error information (Player)
- Generated API code using spec version 0.1.89 (TidalAPI)

### Fixed
- Fixed critical AVContentKeySession crash when improved DRM handling is enabled - session was being deallocated during async operations (Player)
- Enhanced DRM license fetch reliability with comprehensive retry logic for auth token expiration (401), network errors, timeouts, and server errors (Player)

### Removed
- Removed broadcast/DJ functionality from the Player module (Player)

## [0.7.7] - 2025-10-14

### Changed
- Coalesce concurrent token refresh operations to prevent duplicate network calls and race-induced downgrades (Auth)

### Fixed
- Fix error handling by introducing a new error type system to better categorize and propagate errors, particularly cancellation errors (TidalAPI)

## [0.7.6] - 2025-10-06

### Fixed
- Prevent forced logout on transient refresh failures. When access token refresh fails due to server errors (5xx) or network/connectivity errors, return stored credentials and retry on the next API call. (Auth)

## [0.7.5] - 2025-09-30

### Changed
- Generated API code using spec version 0.1.83 (TidalAPI)

## [0.7.4] - 2025-09-30

### Changed
- Generated API code using spec version 0.1.82 (TidalAPI)

## [0.7.3] - 2025-09-30

### Changed
- Generated API code using spec version 0.1.82 (TidalAPI)

### Changed
- Auto-resume playback after short conenction drops over Bluetooth. (Player)## [0.7.2] - 2025-09-24

### Fixed
- **TidalAPI Code Generation**: Fixed missing enum default cases (TidalAPI)
- **SwiftLint Violations**: Resolved redundant string enum value violations in generated code (TidalAPI)
- **Code Generation Issues**: Fixed multiple template formatting and compilation issues (TidalAPI)
- Fixed actual AudioQuality calculation returned on the new Playback endpoints (Player)

## [0.7.0] - 2025-09-23

### Added
- **Appreciations API**: New `AppreciationsCreateOperationMeta` model for enhanced creation operations (TidalAPI)

### Changed
- **Shares API**: Renamed "UserShares" related classes and endpoints to "Shares" (TidalAPI)
  - `UserSharesAPI` → `SharesAPI`
  - `UserSharesAPITidal` → `SharesAPITidal`
  - Updated related model classes and endpoints accordingly
- Updated TidalAPI module with latest OpenAPI spec version 0.1.79 (TidalAPI)
- Enhanced API specifications for Playlists, Search Suggestions, Tracks, and User Collections (TidalAPI)

## [0.6.0] - 2025-09-11

### Added
- **Appreciations API**: New endpoint for creating user appreciations of artists (TidalAPI)
- **Artist Following System**: Complete follower/following relationship management (TidalAPI)
  - Get artist followers and following lists
  - Follow/unfollow artists with proper authentication
  - Viewer context metadata for relationship states
- Enhanced Artists API with follower/following relationship support (TidalAPI)

### Changed
- Updated TidalAPI module with latest OpenAPI spec version 0.1.71 to 0.1.73 (TidalAPI)
- Artist Claims API now requires `countryCode` parameter (TidalAPI)
- Artists include parameter now supports `followers` and `following` options (TidalAPI)

### Removed
- Deprecated `ArtistClaimId` model (replaced with string type) (TidalAPI)

## [0.5.2] - 2025-09-10

### Changed
- Copyright changed to Struct instead of String in TracksAttributes
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.5.1] - 2025-08-26

### Fixed
- Implemented DRM fixes to Player module behind FF (Player)

## [0.5.0] - 2025-08-26

### Added
- Added ExternalLinkPayload to include nullable links (TidalAPI)
- Added lyricsIdPatch and lyricsPost for single lyric creation and update (TidalAPI)

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.4.4] - 2025-08-19

### Added
- Added GenresAPI for managing music genre data (TidalAPI)
- Added TrackSourceFilesAPI for track source file management (TidalAPI)

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.4.3] - 2025-07-28

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.4.2] - 2025-07-02

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.4.1] - 2025-06-24

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.4.0] - 2025-06-20

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

### Fixed
- Fixed TidalAPI generator to correctly use discrimiantors
- Improved TidalAPI generator templates to have multi-line constructors

## [0.3.54] - 2025-06-12

### Fixed
- Manually patch autogenerated TidalAPI module to fix parsing inside `ArtistsMultiDataDocumentIncludedInner` (Tidal API)

## [0.3.53] - 2025-06-06

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.3.52] - 2025-05-09

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

## [0.3.51] - 2025-04-14

### Added
- Extra metada and new tag StreamingSessionStart (Player)

### Fixed
- Fixed Identifiable conformance of certain object types in the TidalAPI module generator (Tidal API)

## [0.3.50] - 2025-04-01

### Changed
- Updated TidalAPI module with latest OpenAPI spec (Tidal API)

### Fixed
- Fixed TidalAPI module generation (Tidal API)

## [0.3.49] - 2025-02-26

### Added
- Support local playback in certain cases (Player)

## [0.3.48] - 2025-01-10

### Fixed
- Removed user login check in RequestHelper (Tidal API)

## [0.3.47] - 2024-11-29

### Fixed
- Report output sample rate to AVAudioSession to fix DAC support (Player)

## [0.3.46] - 2024-11-26

### Changed
- Disable file encription for OfflineStorage DB (Player)
- Updated Tidal API module with latest OpenAPI spec (Tidal API)

### Fixed
- Configure Player logger earlier to catch some possible bootstrap errors (Player)
- Fix AuthLoggable metadata in some cases (Auth)

## [0.3.45] - 2024-11-12

### Added
- Added error code in logs (Auth)
- Logging in case of keychain error (Auth)

### Changed
- Unify logging metadata keys (Auth)

## [0.3.44] - 2024-11-11

### Fix
- Fix implementation of `offlinePrivilegeCheck` in PlayerEngine (Player)

## [0.3.43] - 2024-11-08

### Removed
- Delete FF `shouldSendEventsInDeinit` and code related to it

## [0.3.42] - 2024-11-05

### Added
- Add Offline playback privilege check (Player)

### Changed
- Moved OfflineEntry expiry check behind development flag until revalidation is fully implemented (Player)

## [0.3.41] - 2024-10-28

### Added
- Add TidalAPI module (TidalAPI)
- Add logic in Player to handle issue when media services are reset (Player)
- Add player item monitor for when an item reaches the end when action at end is none (Player)

### Removed
- Remove old Catalogue module (Catalogue)

### Changed
- Change how external players are provided so they can be changed at runtime (Player)

## [0.3.40] - 2024-10-23

### Added
- Added support for `OfflinePlay` events with new OfflineEngine (Player)

### Fixed
- Update client configuraiton correctly in OfflineEngine when it changes (Player)
- Save the `actualProductId` when backend returns a different product than requested (Player)
- Fix canPlay checks for new OfflineEngine items (Player)

## [0.3.39] - 2024-10-22
### Changed
- Make OfflineEngine non-optional in Player setup (Logging)
- Improved License handling for Offlined items (Player)
- Rename Offlined HLS assets (Player)

### Fixed
- Fix OfflineItem data race in download finalization (Player)

## [0.3.38] - 2024-10-18
### Changed
- Make source optional + added documentation (Logging)
- Refactor OfflineEngine Listener setup and handling (Player)

### Added
- Add `Common` product (SDK)
- Add FF `shouldNotPerformActionAtItemEnd` for not performing any action when item reaches end (Player)

### Fixed
- Fix OfflineItem size calculation
- Fix OfflineEntry deletion edge cases

## [0.3.37] - 2024-10-15

### Added
- Calculate size of downloaded MediaProducts (Player)
- Upgraded OfflineEngine from dev flag to feature flag (Player)
- New AnyCodable Extras class for the PlayLog metadata (Player)

### Fixed
- Reworked AVQueuePlayerWrapper and cache integration to try to solve an enqueue crash (Player)

## [0.3.36] - 2024-10-10
### Added
- Add new FF `shouldPauseAndPlayAroundSeek` and related logic to pause and play around the seek call (Player)
- Simple logging API (Logging)

### Removed
- Remove unnecessary logging in Player (Player)

### Changed
- Better error descriptions in Auth (Auth)

## [0.3.35] - 2024-09-24
### Added
- Add more logging in Player (Player)
- Add `sendAllEvents` func in `TidalEventSender` (EventProducer)

## [0.3.34] - 2024-09-17
### Changed
- Format unformatted code
- Update unit test action
- Do not set up logging system in the Auth module (Logging)
- Update Logging library version to latest version (Logging)
- Add support to new logging structure in Auth (Auth)
- Update StreamingMetrics support for new offliner (Player)
- Integrate new OfflineStorage layer into OfflineEngine and PlaybackEngine (Player)
- Make OfflineStorage optional for PlaybackEngine for now (Player)

### Added
- Add common code for logging (Logging)
- Add logging support in Player (Player)
- Add database-backed persistence layer for Asset Cache (Player)
- Add database-backed persistence layer for Offline (Player)
- Public interface for OfflineEngine (Player)

### Removed
- Remove `setupUserConfiguration` from `Player` (Player)

### Fixed
- Fix parsing error in `clientIdFromToken` in `CredentialsSuccessDataParser` (Player)

## [0.3.33] - 2024-09-10
### Changed
- Do not set up logging system in the Auth module (Auth)

## [0.3.32] - 2024-09-3
### New
- New `MediaProduct.referenceId` and `MediaProduct.extras` fields as part of the Player spec (Player)

### Removed
- `isStallWhenTransitionFromEndedToBufferingEnabled` from `FeatureFlagProvider` (Player)
- `Interruption` as a subclass of `MediaProduct` (Player)
- `ProgressEvents` are no longer reported (Player)

### Changed
- Allow calls to `setNext` with the same `productId` but with a different type of `MediaProduct` class. (Player)

## [0.3.30] - 2024-08-27
### Changed
- Reworked the encoding logic of the payloads (EventProducer)

## [0.3.29] - 2024-08-13
### Changed
- Add more log data in the error message to help with debugging (Player)

## [0.3.28] - 2024-08-06 
### New
- Multiple unit tests for Playlog (Player)

### Fixed
- Made accessing credentials thread safe (Auth)

## [0.3.27] - 2024-07-30 
### New
- Use [swift-log](https://github.com/apple/swift-log) library for logging different events (Auth)

### Fixed
- Fixed crash for the new cache implementation in AVQueuePlayerWrapper (Player)

## [0.3.26] - 2024-07-23 
### Fixed
- Made access to the database queue thread-safe (EventProducer)

### Changed
- Refactoring of configuration and schedulers (EventProducer)
- Invalidate existing schedulers in case of reconfiguration (EventProducer)
- Throw error in case of misconfiguration (EventProducer)

## [0.3.25] - 2024-07-09 
### Fixed
- Readme had Polish language link instead of English
- Attempt to fix crashes + better logging (EventProducer)

### New
- Added new empty catalogue module
- Check Queue Size (EventProducer)
- Added step to update chagelog in readme when releasing a new version

## [0.3.24] - 2024-06-17 
### Fixed
- Fixed SQLITE_LOCKED errors (EventProducer)
- Enforced Player cache delegate calls in the same queue as playback (Player)
- Playback was not stopping immediately on reset (Player)
- Fix for long buffering due to caching in some situations (Player)

### Changed
- Split GenericMediaPlayer responsibilities (Player)

## [0.3.23] - 2024-06-11 
### Changed
- Improved caching implementation for AVPlayer (Player)

### New
- New FeatureFlag for the improved caching implementation (Player)
- New sessionTag in StreamingMetrics to track new caching implementation (Player)
- Support for new immersiveAudio param in playbackinfo (Player)

## [0.3.22] - 2024-06-10 
### Changed
- Use absolute URLs in documentation links
- Update Common module README.md
- Move PlayLog tests to a separate GH Action
- Migrate `shouldSendEventsInDeinit` dev flag to production
### Fixed
- Steps for ClientCredentials flow (Auth)
- Test flakiness in PlayerEventSender (Player)
- Append `client_unique_key` only if present (Auth)

## [0.3.21] - 2024-05-27 
### Added
- Add `.CACHING_DISABLED` tag to Player metrics (Player)
- Added new PlayerError `.PENotSupported` for media not supported (Player)
- Use of `@_exported Common` with all of our Products
### Changed
- Removed `clientToken` from Player bootstrap (Player)
- Renamed `Environment` to `BuildEnvironment` (EventProducer)
- Align EventProducer interface implementation with other modules (EventProducer)
### Fixed
- Fix unhandled errors while preloading (Player)

## [0.3.20] - 2024-05-24
### Added
- Add playlog tests - 8 (Player)
### Changed
- Delete all code related to old auth and remove new Auth FF (Player)
### Fixed
- Fixed encoding of sessionProductType as a String in StreamingSessionStart (Player)

## [0.3.19] - 2024-05-23
### Added
- Add playlog tests (Player)

### Changed
- Replace Scopes with Set + migrate stored `Credentials` (Auth)
- Spec conformance - interface segregation (Auth)
- Don't check `offlineMode` when sending `PlayerEvents` (Player)
- Removed `clientVersion` parameter from Player bootstrap (Player)

## [0.3.18] - 2024-05-14
### Added
- New FeatureFlag to control Player catching (Player)
- New StreamingMetrics Tag to monitor playback of cached items (Player)
- Unit tests for play log (Player)
### Changed
- Renamed default FeatureFlagProvider from '.live' to '.standard'

## [0.3.17] - 2024-05-07
### Added
- HTTPBody data to the request (Auth)
- Support for Stage endpoint (Auth)

## [0.3.16] - 2024-05-07
### Added
- Support for keychain sharing (Auth)
- Default listener queue on player bootstrap (Player)
- Add a new workflow to verify CHANGELOG.md update status
- Add uts for streaming privileges handler when in offline mode (Player)
### Fixed
- Fix for SwiftLint warnings on test targets
### Changed
- Made some PlayerListener protocol methods optional (Player)
- CredentialsProvider: isUserLoggedIn and removed isLoggedIn from Auth
### Removed
- Scopes validation (Auth)

## [0.3.15] - 2024-04-26
### Added
- Initial support for Uploaded Content
- Create package documentation catalogues
### Fixed
- Player bootstrap to include shouldUseEventProducer (Player)
- Linter improvements and fixes
### Changed
- Update internal dependencies
- Refactored EventProducer Environment usage (EventProducer)
- Adjust auth documentation (code samples, texts)
- Emit events in didSet of current and next items in PlayerEngine instead of deinit of PlayerItem (Player)
### Removed
- Disable streaming privileges when entering offline mode

## [0.3.14] - 2024-04-12
### Added
- Unit tests (Player)
- Initial setup for a test app
### Changed
- Move feature flags from develop to production

## [0.3.13] - 2024-04-10
### Fixed
- Bug-fixing the withRemovedQuery method

## [0.3.12] - 2024-04-10
### Fixed
- Semver comparison
### Changed
- Unit tests preparation

## [0.3.11] - 2024-04-10
### Added
- Workflow to run FOSSA scans on PRs to main branch
### Fixed
- An attempt to fix the versioning
### Changed
- Increase the timeout of the optimizedWait method due to flaky tests

## [0.3.10] - 2024-04-05
### Added
- Use EventProducer in Player (Player)
- Inject EventSender in PlayerEventSender (Player)
- Missing public in EventSenderMock (EventProducer)
### Changed
- Make EventSender testable

## [0.3.9] - 2024-04-04
### Added
- Auth sub-status error handling

## [0.3.8] - 2024-04-02
### Fixed
- Compiler warnings due to deprecated api usage
- Crash when playing video in PIP and skipping to the next item (Player)
### Changed
- Internal package update
- Increase timeout to address flaky tests in CI
### Removed
- Remove pause call in PlayerEngine reset method (Player)

## [0.3.7] - 2024-03-28
### Added
- Enabling the Event Producer for watchOS & to support Auth Module integration (Auth)
### Changed
- Move FileManagerClient to PlayerWorldClient
- Align Auth Feature flag
- Make auth config non-throwable (Auth)
- Increase timeout to address flaky tests in CI

## [0.3.6] - 2024-03-26
### Added
- Unit tests
- Generate DocC documentation
### Changed
- Use xcodebuild for Player tests
### Fixed
- Logout not working

## [0.3.5] - 2024-03-12
### Fixed
- Volume normalisation

## [0.3.4] - 2024-03-06
### Removed
- "Demo app" & adding Auth Test App as a replacement
### Fixed
- Token usage bug

## [0.3.3] - 2024-02-26
### Added
- Player test app
- Streaming privileges with async await
- Allow custom redirect URI
### Changed
- Make clientName nullable

## [0.3.2] - 2024-02-19
### Changed
- Align Auth with specification, pt3 (Auth)

## [0.3.1] - 2024-02-19
### Added
- Co-ownership for the PACE team to code owned by BITS
### Changed
- Align Auth with specification, pt2 (Auth)

## [0.3.0] - 2024-02-13
### Added
- Player library to target for demo app (Player)
- Mp3 AudioCodec (Player)
- Tests to AuthProvider+Player
- Linter plugin in PlayerTests and address violations
### Changed 
- Align Auth with specification (rename Credentials to Tokens) (Auth)
- Change shouldUseAuthModule to true
- Update tests dependencies
- Rename blacklisted(category) to blocked (EventProducer)
- Package.swift maintenance
### Fixed
- Bearer Auth Token
- Fix slow tests on Auth module

## [0.2.9] - 2024-02-13
### Added
- Streaming privileges preparation (Player)
- Support new reactions value in DJSessionMetadata (Player)
- Support playback of DRM-free tracks using AVPlayer (Player)
### Changed 
- Improve Xcode test settings for Player module (Player)
- Add playbackSessionId to Offlineplay (Player)
### Fixed
- Retry attempts take more than 5 minutes (Auth)
- Make Renovate less noisy

## [0.2.8] - 2024-02-08
### Fixed
- Retry attempts take more than 5 minutes (Auth)

## [0.2.7] - 2024-02-05
### Fixed
- Increase timeout (Player)
- Regression crash on DRM handling (Player)

## [0.2.6] - 2024-02-02
### Fixed
- Loudness normalization values
### Added
- Auth in FairPlayLicenseFetcher and PlaybackInfoFetcher
- Auth in DJProducer

## [0.2.5-drm-crash-fix] - 2024-02-05
### Fixed
- Regression on AVPlayer DRM handling when switching tracks quickly (Player)

## [0.2.5] - 2024-01-30
### Added
- Preparation for tests
- LoginResponse - made properties public
- Code ownership to mobile platform team
- Extended AuthProvider protocol
### Changed
- Replace enum AuthResult with Swift.Result
- Improve mock classes

## [0.2.4] - 2024-01-25
### Added
- Add new flag shouldStallWhenTransitionFromEndedToBuffering in GenericMediaPlayer (Player)
- Preparation of Integration of Auth module into Player (Player)
- Codeowners
### Changed
- Updated playbackinfo endpoint to Streaming API V5 (Player)
- Move all used methods to AuthProvider protocol
- Replace enum AuthResult with Swift.Result
- LoginResponse - made properties public

## [0.2.3] - 2024-01-10
### Added
- New Player module based on BoomBox 0.0.70
### Fixed
Fix to loudness normalization during streaming (Player)

## [0.2.2] - 2023-12-19
### Added
- Set credentials functionality that allows to set existing credentials from the outside (useful for migration purposes) (Auth)
- Simplify integration and tests on clients

### Fixed
- Proper URL formatting for refresh token (EventProducer)

## [0.2.1] - 2023-12-12
### Fixed
- UserID Handling from the server (Auth)
- Unify returning errors for Auth (Auth)
- Send monitoring info only if it is not empty (EventProducer)

## [0.2.0] - 2023-12-08
### Fixed
- Make TIDAL Error non-optional

## [0.1.9] - 2023-11-30
### Changed
- Improve refreshToken() error handling and testing (EventProducer)
- Evaluate upgrade if clientId doesn't match with the stored one
- Update GRDB to 6.22.0

## [0.1.8] - 2023-11-21
### Changed
- Clear-up monitoring data when sending the Monitoring event to server (EventProducer)

## [0.1.7] - 2023-11-17
### Added
- Enable tvOS and watchOS as targets

## [0.1.6] - 2023-11-08
### Changed
- Rollback swiftLint version to align with the main project usage.

## [0.1.5] - 2023-11-08
### Added
- Token refresh feature (EventProducer)
- SwiftLint integration (EventProducer)

## [0.1.4] - 2023-11-03
### Fixed
- Legacy Event parsing (EventProducer)
### Added
- Authorisation (EventProducer)

## [0.1.3] - 2023-10-25
### Fixed
- Background processing issues (EventProducer)
- Formatting for ClientID and Token parameters (EventProducer)

## [0.1.2] - 2023-10-16
### Added
- Logic to include device information for sent events (EventProducer)

## [0.1.1] - 2023-10-11
### Changed
- API endpoint update (EventProducer)

## [0.1.0] - 2023-10-11
### Added
- Initial EventProducer module release for iOS.
