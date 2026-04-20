@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD RCPT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_RCPT
  as select from zopd_rcpt_bill
  association to parent ZHIMS_I_OPD_BILL as _parent on  $projection.opd_bill  = _parent.opd_bill
                                                    and $projection.payer     = _parent.payer
                                                    and $projection.payeruhid = _parent.payeruhid
{
  key opd_bill,
  key slno,
  key payer,
  key payeruhid,
      paymentmode,
      @Semantics.amount.currencyCode: 'cuky'
      opdamount,
      marchantbank,
      traceno,
      approvalcode,
      ecsno,
      chequeno,
      documentsno,
      opddate,
      bank,
      cuky,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _parent
}
