# DynamicModulesAttributes

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**headerActions** | **[String]** | Actions available in the module header. SPOTLIGHT_INFO opens information about TIDAL Spotlight. Clients choose the presentation and ignore unsupported actions, including UNKNOWN. | 
**previewLayout** | **String** | Presentation intent for the items in a dynamic module preview; clients own the concrete rendering. GRID means artwork-forward tiles or cards, LIST detail-forward rows, SHORTCUT compact quick-access items, TAB one tab per item presenting the selected item, and UNKNOWN an unsupported layout: skip the module or use a safe default. | 
**subtitle** | **String** | Subtitle of the module | [optional] 
**title** | **String** | Title of the module | [optional] 
**viewAllLayout** | **String** | Presentation intent for the items on a dynamic module&#39;s view-all screen, omitted when the module has none; clients own the concrete rendering. GRID means artwork-forward tiles or cards, LIST detail-forward rows, and UNKNOWN an unsupported layout: skip the module or use a safe default. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


