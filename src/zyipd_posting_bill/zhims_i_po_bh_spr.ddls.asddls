@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead SPR'

define view entity ZHIMS_I_PO_BH_SPR
  as select from zpobh_spr
  association to parent ZHIMS_I_IPD_POSTINGBILL_HDR as _FBILL_HDR on  $projection.Patientid = _FBILL_HDR.PatientId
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
      matgrp        as Matgrp,
      matalias      as Matalias,
      payercat      as Payercat,
      payeruhid     as Payeruhid,
      payername     as Payername,
      cukyfield     as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rate          as Rate,

      _FBILL_HDR
}

