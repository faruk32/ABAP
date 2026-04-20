@EndUserText.label: 'REFUND MODE'
define abstract entity ZOPD_REFUND_MODE
  //  with parameters
  //    parameter_name : zamount
{
  //  CUKY        : abap.cuky;
  //  @Semantics.amount.currencyCode : 'CUKY'
  //  PAYAMOUNT   : zamount;
  @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAYMNT_MODE', element: 'text' }}]
  @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  PAYMENTMODE : zpaymnt_mode;
  REFNO       : zdoc_no;

}
