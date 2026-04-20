@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bill Head Discount C view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZC_BILLHEAD_DISCOUNT
  as projection on zi_billhead_discount
{
  key Mtart,
  key Billhead,
  key Subbillhead,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerAccountGroup'},
            additionalBinding: [
            { localElement: 'Payeruhid', element: 'Customer' , usage: #FILTER },
            { localElement: 'Name', element: 'CustomerName' , usage: #FILTER }
            ] }]
  key Payer,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'Payerid'},
        additionalBinding: [{ localElement: 'Payer', element: 'CustomerAccountGroup' , usage: #RESULT },
        { localElement: 'Name', element: 'CustomerName' , usage: #RESULT }] }]
  key Payeruhid,
      Name,
      discount,
      _parent : redirected to parent ZC_FBILL_HEAD

}
