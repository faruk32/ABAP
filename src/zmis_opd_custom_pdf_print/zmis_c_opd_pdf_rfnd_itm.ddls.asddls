@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: OPD MIS for Refund - Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZMIS_C_OPD_PDF_RFND_ITM
  as projection on ZMIS_I_OPD_PDF_RFND_ITM
{
  key opdbill,
  key RFNDNO,
  key payer,
  key payeruhid,
      payername,
      patient_id,
      pat_name,
      zdate,
      ztime,
      either,
      paymentmode,
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      gross_amount,
      @Semantics.amount.currencyCode: 'cuky'
      discount,
      @Semantics.amount.currencyCode: 'cuky'
      amount,
      @Semantics.amount.currencyCode: 'cuky'
      net_amount,
      @Semantics.amount.currencyCode: 'cuky'
      refund_amount,
      refunddate,
      refundedby,
      @Semantics.amount.currencyCode: 'cuky'
      due_amount,
      @Semantics.amount.currencyCode: 'cuky'
      rcpt_amount,
      /* Associations */
      _parent : redirected to parent ZMIS_C_OPD_PDF_HDR
}
