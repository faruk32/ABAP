@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View For Bed Assign'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_BEDASSIGN
  provider contract transactional_query
  as projection on ZI_BEDASSIGN
{
  key BedId,
  key BedType,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_BED_AVAILABILITY', entity.element: 'value_low',  useForValidation: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
//      @ObjectModel:{ text:{ element: [  '' ]}}
      @UI.textArrangement: #TEXT_SEPARATE
      Availability
}
