@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead Doctor'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_I_PO_BH_DOC
  as select from zpobh_doc

  association to parent ZHIMS_I_IPD_POSTINGBILL_HDR   as _FBILL_HDR on  $projection.Patientid = _FBILL_HDR.PatientId
                                                                       and $projection.Ipdbill   = _FBILL_HDR.IpdBill

{
  key patientid     as Patientid,
  key ipdbill       as Ipdbill,
  key itmno         as Itmno,
  key currentdate   as Currentdate,
  key matnr         as Matnr,
      admid         as Admid,
      admissiondate as Admissiondate,
      matdesc       as Matdesc,
      matgrp        as Matgrp,
      billhead      as Billhead,
      subbillhead   as Subbillhead,
      payercat      as Payercat,
      payeruhid     as Payeruhid,
      payername     as Payername,
      cukyfield     as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rate          as Rate,

     _FBILL_HDR

}
