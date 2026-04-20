@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Payment Details Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZHIMS_I_zphar_rcpt_itm
  as select from zphar_rcpt_itm
  association     to parent ZHIMS_I_zphar_rcpt as _phar_rcpt on  $projection.BillNo     = _phar_rcpt.BillNo
                                                             and $projection.ZpatientId = _phar_rcpt.ZpatientId
                                                             and $projection.Rcptno     = _phar_rcpt.Rcptno
  association [1] to I_BusinessUserBasic       as _createdby on  $projection.Zcreatedby = _createdby.UserID
  association [1] to I_BusinessUserBasic       as _changedby on  $projection.Zchngdby = _changedby.UserID
  //  composition of ZHIMS_I_zphar_rcpt as _phar_rcpt
{
  key bill_no                   as BillNo,
  key zpatient_id               as ZpatientId,
  key rcptno                    as Rcptno,
  key item_no                   as ItemNo,
      zpaymnt_mode              as ZpaymntMode,
      @Semantics.amount.currencyCode: 'cuky'
      zamt                      as Zamt,
      zmerchant_bank            as ZmerchantBank,
      trace_no                  as TraceNo,
      apprvl_code               as ApprvlCode,
      ecs_no                    as EcsNo,
      cheque_dd_no              as ChequeDdNo,
      zdoc_no                   as ZdocNo,
      zdate                     as Zdate,
      zbank                     as Zbank,
      cuky                      as Cuky,
      @Semantics.user.createdBy: true
      zcreatedby                as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat                as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby                  as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged           as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged              as Zlastchanged,
      _createdby.PersonFullName as createdby,
      _changedby.PersonFullName as changedby,
      _phar_rcpt,
      _createdby,
      _changedby
      // _association_name // Make association public
}
