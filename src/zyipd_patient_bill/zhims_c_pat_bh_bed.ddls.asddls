@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead BED C View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PAT_BH_BED
  as projection on ZHIMS_I_Pat_BH_BED
{
  key Patientid,
  key Ipdbill,
  key Itmno,
  key Currentdate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_bedid', element: 'Bedid' },
      additionalBinding: [{ localElement: 'Matdesc', element: 'Bedtype' , usage: #FILTER_AND_RESULT }]
      }]
  key Matnr,
      Admid,
      Admissiondate,
      Matdesc,
      Matgrp,
      Billhead,
      Subbillhead,
      Discount,
      Cancelrsn,
      Payercat,
      Payeruhid,
      Payername,
      Noofdays,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Amount,
      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR

} //where Amount > 0
