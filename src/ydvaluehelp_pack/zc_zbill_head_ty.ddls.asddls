@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBILL_HEAD_TY'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_ZBILL_HEAD_TY
  provider contract transactional_query
  as projection on ZI_ZBILL_HEAD_TY
{
      @UI.hidden: true
  key Billheadid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BILLHEAD', element: 'text' }, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Bill Head'

  key Billhead,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SUBHEAD', element: 'text' }, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Bill Sub Head'
      Billsubhead
}
