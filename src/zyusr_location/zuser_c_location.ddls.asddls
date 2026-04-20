@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption User location'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZUSER_C_LOCATION
  provider contract transactional_query
  as projection on ZUSER_I_LOCATION as Userlocation
{
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
           distinctValues: true, useForValidation: true }]
      @Consumption.filter:{multipleSelections: false}
  key UserId,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Name'
      Name,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_USR_LOCATION', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Location,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged
}
