@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payer bed header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZC_PAYER_BED_HDR
  provider contract transactional_query
  as projection on ZI_PAYER_BED_HDR
{
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerAccountGroup'},
              additionalBinding: [
              { localElement: 'uhid', element: 'Customer' , usage: #FILTER },
              { localElement: 'name', element: 'CustomerFullName' , usage: #FILTER }
              ] }]
  key Payer,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'Customer'},
            additionalBinding: [{ localElement: 'payer', element: 'CustomerAccountGroup' , usage: #RESULT },
            { localElement: 'name', element: 'CustomerFullName' , usage: #RESULT }] }]
  key Uhid,
      Name
      /* Associations */
//      _child : redirected to composition child ZC_PAYER_BED_ITEM
}
