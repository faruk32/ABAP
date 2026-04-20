@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Total Refund Amount'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_TOTAL_REFUND_AMOUNT
  as select from ZMIS_PHAR_REFUND
{
  key UHID,
  key zrfndBillNo,
  key zrefund,
      sum(refundamount) as refundamount
}
group by
  UHID,
  zrfndBillNo,
  zrefund
