@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for OPD Report Delivery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_OPD_RDEL_HDR
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_RDEL_HDR
{
@Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
additionalBinding: [{ localElement: 'AmountDue' , element: 'DUEAMOUNT' , usage: #RESULT},
                      {localElement: 'Cuky' , element: 'CUKY', usage: #RESULT} ]}]
  key ZbillNo,
      @Semantics.amount.currencyCode: 'Cuky'
      AmountDue,
      Cuky,
      @Semantics.systemDateTime.localInstanceLastChangedAt:   true
      Zlcllastchanged,
      @Semantics.systemDateTime.createdAt:   true
      Zlastchanged,
      /* Associations */
//      _child : redirected to composition child ZHIMS_C_OPD_RDEL_ITEM,
      _service : redirected to composition child ZHIMS_C_OPD_RDEL_SERVICE
      // Make association public
}
