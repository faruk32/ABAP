@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'REFUND QUAN'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZVH_PHAR_REFUND_QTY
  as select from ZHIMS_I_zphar_rfnd_item
{
  key  Drug,
  key  _phar_rfnd_hdr.Zdate as rdate,
       UnitField,
       @Semantics.quantity.unitOfMeasure: 'UnitField'
       sum (RfndQty)        as TOTALRFNDQTY
}
group by
  Drug,
  UnitField,
  _phar_rfnd_hdr.Zdate
