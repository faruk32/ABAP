@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead OT Surgery C View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PAT_BH_ot
  as projection on ZHIMS_I_PAT_BH_OT
{
  key Patientid,
  key Ipdbill,
  key Itmno,
  key Currentdate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_SURG_DRUG', element: 'Material' },
      additionalBinding: [{ localElement: 'Matdesc', element: 'Description' , usage: #FILTER_AND_RESULT }]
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
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,
      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
}
//where
//  Rate > 0
