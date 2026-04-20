@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_OPD_REFUND
  as select from zopd_refund         
  association [*] to I_CurrencyText          as _Currency on $projection.Zcukyfield = _Currency.Currency
  composition [*] of ZHIMS_I_OPD_REFUND_ITEM as _item
{
  key zbillno         as Zbillno,
  key zrefundno       as Zrefundno,
      zpatientid,
      zpatientname,
      zdate           as Zdate,
      ztime           as Ztime,
      @ObjectModel.foreignKey.association: '_Currency'
      zcukyfield      as Zcukyfield,
      @Semantics.amount.currencyCode :'Zcukyfield'
      zamount         as Zamount,
      zpaymentmode    as Zpaymentmode,
      chequeno        as Chequeno,
      zbank           as Zbank,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _Currency,
      _item
}
