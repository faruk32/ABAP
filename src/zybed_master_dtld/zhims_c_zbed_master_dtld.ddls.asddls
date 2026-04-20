@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Bed Master Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZBED_MASTER_DTLD
  provider contract transactional_query
  as projection on ZHIMS_I_ZBED_MASTER_DTLD
{
  key Bedid,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_BEDTYPE', entity.element: 'MaterialDescription'}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key BedType,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_LOCATION', entity.element: 'value_low'}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.value.derivedFrom: [ 'Location' ]
  key Location,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_FLOOR', entity.element: 'text'}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Floor'
      Floor,
      WardNo,
      WardDesc,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_BED_AVAILABILITY', entity.element: 'value_low'}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Bed Availability'
      Availability,
      @Consumption.valueHelpDefinition: [{ entity.name: 'zvh_dummy_bed_status', entity.element: 'value_low'}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Dummy Bed Status'
      Dummystatus,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged

}
