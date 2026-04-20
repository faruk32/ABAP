@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead SPR'

define view entity ZHIMS_I_PAT_BH_SPR
  as select from zpatbh_spr
  association to parent ZHIMS_I_ZIPD_FBILL_HDR as _FBILL_HDR on  $projection.Patientid = _FBILL_HDR.PatientId
                                                             and $projection.Ipdbill   = _FBILL_HDR.IpdBill


{
  key patientid     as Patientid,
  key ipdbill       as Ipdbill,
  key itmno         as Itmno,
  key currentdate   as Currentdate,

  key matnr         as Matnr,
  key subbillhead   as Subbillhead,
      billhead      as Billhead,
      admid         as Admid,
      admissiondate as Admissiondate,
      matdesc       as Matdesc,
      matalias      as Matalias,
      matgrp        as Matgrp,
      discount      as Discount,
      cancelrsn     as Cancelrsn,
      payercat      as Payercat,
      payeruhid     as Payeruhid,
      payername     as Payername,
      cukyfield     as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rate          as Rate,

      _FBILL_HDR
}
