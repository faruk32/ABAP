@EndUserText.label: 'CANCEL POP UP'
@Metadata.allowExtensions: true
define abstract entity ZRETURN_POPUP_ABSTRACT
  //  with parameters parameter_name : parameter_type
{
  @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_CANCEL_REASON_OPD', element: 'text' }}]
  @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  @EndUserText.label: 'Return Reason'
  Return_reson : zcancel_reason;

}
