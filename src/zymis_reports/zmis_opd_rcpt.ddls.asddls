@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS FOR OPD Receipt list'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMIS_OPD_RCPT
  as select from ZHIMS_I_OPD_RCPT
  association [1] to I_BusinessUserBasic as _createdby on $projection.zcreatedby = _createdby.UserID
  association [1] to I_BusinessUserBasic as _changedby on $projection.zchngdby = _changedby.UserID
{
  key opd_bill                                      as billno,
  key slno,
  key payer,
  key payeruhid,
      paymentmode,
      concat(slno,concat('RCPT/',opd_bill))         as rcptno,
      _parent.pat_name                              as pat_name,
      _parent.pat_name                              as paymentdoneby,
      _parent.patient_id                            as pat_code,
      @Semantics.amount.currencyCode: 'cuky'
      opdamount                                     as rcpt_amnt,
      marchantbank,
      traceno,
      approvalcode,
      ecsno,
      chequeno,
      documentsno,
      bank,
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      _parent.rcpt_amount                           as total_rcpt_amnt,
      @Semantics.amount.currencyCode: 'cuky'
      _parent.net_amount  +   _parent.refund_amount as total_billamt,
      @Semantics.amount.currencyCode: 'cuky'
      _parent.refund_amount                         as total_rfndamt,
      //      @Semantics.amount.currencyCode: 'cuky'
      //      _bill.gross_amount as gross_amount,
      //      @Semantics.amount.currencyCode: 'cuky'
      //      _bill.net_amount as net_amount,
      _parent.vdate                                 as billdate,
      _parent.either                                as billtype,
      //      _parent.vdate             as bill_date,
      //      @Semantics.amount.currencyCode: 'cuky'
      //      _parent._child.amount  as docamt,
      //      _parent._child.refundstatus as docamtrefund,
      //      @Semantics.amount.currencyCode: 'cuky'
      //      _refund._CLINICZ.amount  as refunddocamt,
      //      @Semantics.amount.currencyCode: 'cuky'
      //      _parent._child1.amount as hosamt,
      //      _parent._child1.refundstatus as hosamtrefund,
      //      @Semantics.amount.currencyCode: 'cuky'
      //      _refund._SERVICE.amount as refundhosamt,
      zcreatedby,
      _createdby.PersonFullName                     as createdby,
      zcreatedat,
      zchngdby,
      _changedby.PersonFullName                     as changedby,
      zllastchanged,
      zlastchanged,
      //      _bill,
      /* Associations */
      _parent,
      _createdby,
      _changedby

      //    _association_name // Make association public
}
