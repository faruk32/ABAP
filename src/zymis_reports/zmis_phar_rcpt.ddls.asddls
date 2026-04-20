@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for MIS PHAR RCPT'
@Metadata.ignorePropagatedAnnotations: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define root view entity ZMIS_PHAR_RCPT
  as select from ZHIMS_I_zphar_rcpt
  association [1] to ZHIMS_I_PHAR_BILL   as _BILL      on  $projection.BillNo = _BILL.ZpharBillNo
  association [1] to ZHIMS_I_PATIENT_REG as _pat       on  $projection.ZpatientId = _pat.customerid
  association [1] to ZHIMS_I_zphar_rfnd  as _rfnd      on  $projection.BillNo = _rfnd.zrfndBillNo
                                                       and _rfnd.TotalRefAmt    > 0
  association [1] to I_BusinessUserBasic as _createdby on  $projection.Zcreatedby = _createdby.UserID
  association [1] to I_BusinessUserBasic as _changedby on  $projection.Zchngdby = _changedby.UserID
  //composition of target_data_source_name as _association_name
{
  key BillNo,
  key ZpatientId,
  key Rcptno,
  key _rcpt_itm.ItemNo,
  key Zdate               as rcptDate,

      _rfnd.zrfndBillNo   as zrfndBillNo,
      _rfnd.Zrefund       as rfndno,
      _rfnd.ZtranDate     as rfnddate,
      _BILL.Zdate         as billdate,
      _BILL.ZcustStatus   as customertype,
      PAT_NAME            as patientname,
      _pat.zage           as Age,
      _pat.zgender        as Gender,
      _rcpt_itm.ZpaymntMode,
      _rcpt_itm.ZdocNo,

      @Semantics.amount.currencyCode: 'Cuky'
      _rcpt_itm.Zamt      as zamt,
      @Semantics.amount.currencyCode: 'Cuky'
      _BILL.ZnetAmt       as BillAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      RecptAmt            as totalRcpt,
      @Semantics.amount.currencyCode: 'Cuky'
      TotalDueAmt         as Dueonbill,
      @Semantics.amount.currencyCode: 'Cuky'
      _rfnd.TotalRefAmt   as refundamt,
      Cuky,
      Zcreatedby,
      _rcpt_itm.createdby as createdby,
      Zcreatedat,
      Zchngdby,
      _rcpt_itm.changedby as changedby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _rcpt_itm,
      _BILL,
      _pat,
      _rfnd,
      _createdby,
      _changedby
      //     _association_name // Make association public   _association_name // Make association public
}
