@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Pharmacy Refund Payout Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_zphar_rfndpay_item
  as projection on ZHIMS_I_zphar_rfndpay_item
{
  
  key ZpatientId,
  key ZrfndBillNo,
  key ZrfndPayNo,
  key ItemNo,
      RefundBill,
      @Semantics.amount.currencyCode: 'Cuky'
      Amount,
      Cuky,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _phar_rfndpay : redirected to parent ZHIMS_C_zphar_rfndpay
}
