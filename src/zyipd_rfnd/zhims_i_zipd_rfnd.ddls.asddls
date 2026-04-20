@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View: IPD Refund'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZIPD_RFND
  as select from zipd_rfnd as  _head
  //**************************************************************
  //Siliguri Rollout Changes on 23.10.2025
  //**************************************************************
    inner join   ZHIMS_I_PATIENT_REG as _pat on(
         _pat.customerid    = _head.zpatient_id
      or _pat.customerid    = _head.finalpid
      or _pat.customerid    = _head.advpatid
    )
    inner join   ZC_Userlocation     as uloc on uloc.user_cb         = $session.user
                                             and(
                                               (
                                                 uloc.Location       = _pat.zloc_detl
                                               )
                                               or(
                                                 uloc.Location       = ''
                                                 and(
                                                   _pat.zloc_detl    = 'KOLKATA'
                                                   or _pat.zloc_detl = 'SILIGURI'
                                                 )
                                               )
                                             )
  //composition of target_data_source_name as _association_name
{
  key _head.billno          as Billno,
  key _head.refund_no       as RefundNo,
      _head.zpatient_id     as Zpatientid,
      _head.finalpid        as Finalpid,
      _head.advpatid        as Advpatid,
      _head.refund_date     as RefundDate,
      _head.adm_id          as AdmId,
      _head.bed_id          as BedId,
      _head.patient_name    as Patientname,
      _head.billtype        as Billtype,
      _head.zfname          as Zfname,
      _head.zmname          as Zmname,
      _head.zlname          as Zlname,
      //      concat_with_space( concat_with_space(zfname, zmname, 1), zlname, 1)as concatenated_name,
      @Semantics.amount.currencyCode: 'cuky'
      _head.amount          as Amount,
      _head.payment_mode    as PaymentMode,
      _head.cheque_dd_no    as ChequeDdNo,
      _head.zbank           as Zbank,
      _head.remarks         as Remarks,
      _head.reversal_reason as ReversalReason,
      _head.attachment,
      _head.mimetype,
      _head.filename,
      _head.cuky            as Cuky,
      @Semantics.user.createdBy: true
      _head.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      _head.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      _head.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      _head.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      _head.zlastchanged    as Zlastchanged
      //    _association_name // Make association public
}
