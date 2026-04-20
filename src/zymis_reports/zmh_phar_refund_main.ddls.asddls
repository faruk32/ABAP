@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS help for refund main table'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMH_PHAR_REFUND_MAIN
  as select from ZHIMS_I_zphar_rfnd
  //  association [*] to ZHIMS_I_PHAR_REFUND_PARTIAL as rfndpart on  $projection.zrfndBillNo = rfndpart.Zrfndbillno
  //                                                             and $projection.Zrefund     = rfndpart.Zrefund

{
  key Zrefund,
  key zrfndBillNo,
  key _PHAR_RFND_PARTIAL.Itemno     as PARTIALITEM,
      UHID,
      ZpatientId,
      ZpatientName,
      ZcustStatus,
      Zdate,
      Ztime,
      payername,
      _PHAR_RFND_PARTIAL.Unitfield  as UNIT,
      _PHAR_RFND_PARTIAL.Drug       as DRUGPART,
      _PHAR_RFND_PARTIAL.Drugdes    as DRUGDESPART,
      _PHAR_RFND_PARTIAL.Batch      as batchpart,
      _PHAR_RFND_PARTIAL.Expdate    as expirydatepart,
      _PHAR_RFND_PARTIAL.Disc       as discPART,
      @Semantics.amount.currencyCode: 'Cuky'
      _PHAR_RFND_PARTIAL.Zrate      as RATEPART,
      @Semantics.quantity.unitOfMeasure: 'UNIT'
      _PHAR_RFND_PARTIAL.Rfndqty    as REFUNDQTYPART,

      @Semantics.amount.currencyCode: 'Cuky'
      _PHAR_RFND_PARTIAL.Amount     as AMOUNTPART,
      _PHAR_RFND_PARTIAL.Refunddate as REFUNDDATEPART,

      Zcreatedby,
      _PHAR_RFND_PARTIAL.Zcreatedat as CREATEDPART,
      _PHAR_RFND_PARTIAL.Zchngdby   as CHANGEDPART,
      Zchngdby,

      Cuky,

      _PHAR_RFND_PARTIAL

}
