@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead BED'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_PO_BH_BED
  as select from zpobh_bed
  association to parent ZHIMS_I_IPD_POSTINGBILL_HDR as _FBILL_HDR on  $projection.Patientid = _FBILL_HDR.PatientId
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
      noofdays      as Noofdays,
      cukyfield     as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rate          as Rate,
      @Semantics.amount.currencyCode: 'Cukyfield'
      amount        as Amount,

      _FBILL_HDR
}
