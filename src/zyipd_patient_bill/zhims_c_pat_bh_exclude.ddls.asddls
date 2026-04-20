@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View Exclude'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PAT_BH_EXCLUDE
  as projection on ZHIMS_I_PAT_BH_EXCLUDE
{
  key Patientid,
  key Ipdbill,
  key Itmno,
  key Currentdate,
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
      Quan,
      @Semantics.quantity.unitOfMeasure: 'Quan'
      Zqty,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Amount,
      Consumflag,
      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
}
where
  Amount > 0
