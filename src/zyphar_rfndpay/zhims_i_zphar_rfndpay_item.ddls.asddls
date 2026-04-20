@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View Item: Pharmacy Refund Payout'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_zphar_rfndpay_item
  as select from zphar_rfndpay_it
  association to parent ZHIMS_I_zphar_rfndpay as _phar_rfndpay on  $projection.ZpatientId  = _phar_rfndpay.ZpatientId
                                                               and $projection.ZrfndBillNo = _phar_rfndpay.ZrfndBillNo
                                                               and $projection.ZrfndPayNo  = _phar_rfndpay.ZrfndPayNo
{
  key zpatient_id     as ZpatientId,
  key zrfnd_bill_no   as ZrfndBillNo,
  key zrfnd_pay_no    as ZrfndPayNo,
  key item_no         as ItemNo,
      refund_bill     as RefundBill,
      @Semantics.amount.currencyCode: 'Cuky'
      amount          as Amount,
      cuky            as Cuky,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _phar_rfndpay
}
