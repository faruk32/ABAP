@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View Posting Exclude'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PO_EXCLUDE
  as projection on ZHIMS_I_PO_EXCLUDE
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
      /* Associations */
      _FBILL_HDR : redirected to parent ZHIMS_C_IPD_POSTINGBILL_HDR
}
