@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: OPD MIS for Receipt - Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZMIS_C_OPD_PDF_RCPT_ITM
//  provider contract transactional_query
  as projection on ZMIS_I_OPD_PDF_RCPT_ITM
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
      zcreatedby,
      zcreatedat,
      zchngdby,
      zllastchanged,
      zlastchanged,
      /* Associations */
      _parent : redirected to parent ZMIS_C_OPD_PDF_HDR
}
