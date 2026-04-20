@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumable billing materials'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_CONSUM_YES
  as select from YVH_CONSUM_MATE
{
  key ZpatientId,
  key ZpharBillNo,
  key Stlocation,
  key ItmNo,
  key conpayerid,
  key conpayerid1,
      admid,
      payer,
      payerid,
      Payername,
      DrugBatch,
      Drugdes,
      @Semantics.amount.currencyCode: 'cukyfield'
      MRP,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      Zqty,
      @Semantics.amount.currencyCode: 'cukyfield'
      amount,
      @Semantics.amount.currencyCode: 'cukyfield'
      DisAmt,
      @Semantics.amount.currencyCode: 'cukyfield'
      rfndamt,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      RfndQty,
      @Semantics.amount.currencyCode: 'cukyfield'
      AdjAmt,
      CukyField,
      UnitField,
      Approved,
      approved1,
      consumable,
      /* Associations */
      _con,
      _conpayerid
}where consumable = 'YES'
