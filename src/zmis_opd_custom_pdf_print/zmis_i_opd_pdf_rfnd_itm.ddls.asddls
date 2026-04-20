@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: OPD MIS for Refund (PDF) - Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMIS_I_OPD_PDF_RFND_ITM
  as select from ZHIMS_I_OPD_BILL
  association to parent ZMIS_I_OPD_PDF_HDR as _parent on $projection.opdbill = _parent.OpdBill
{
  key opd_bill              as opdbill,
  key concat('R', opd_bill) as RFNDNO,
  key payer,
  key payeruhid,
      payername,
      patient_id,
      pat_name,
      zdate,
      ztime,
      either,
      'CASH'                as paymentmode,
      cuky_field            as cuky,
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
      _parent

}
where
  refund_amount > 0.00
