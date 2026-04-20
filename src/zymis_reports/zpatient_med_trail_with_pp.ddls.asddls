@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Patient Medicine Trail With PP unit'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZPATIENT_MED_TRAIL_WITH_PP
  as select from ZMIS_PATIENT_MEDICINE_TRAIL
  association [1] to ZI_BatchPurchPrice as _salesmove on  $projection.DrugBatch   = _salesmove.Material
                                                      and $projection.Batch       = _salesmove.Batch
                                                      and $projection.Stlocation  = _salesmove.StorageLocation
                                                      and $projection.ExpDt       = _salesmove.ShelfLifeExpirationDate
                                                      and _salesmove.PricePerUnit is not initial
{
  key ZpatientId,
  key ZpharBillNo,
  key Stlocation,
  key ItmNo,
  key ExpDt,
      @Consumption.valueHelpDefinition: [
      { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      Location,
      INPNO,
      DrugBatch,
      Batch,
      Drugdes,
      CukyField,
      QuanField,
      @Semantics.amount.currencyCode: 'CukyField'
      MRP,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      Zqty,
      @Semantics.amount.currencyCode: 'CukyField'
      amount,
      //      _salesmove.ppcuky,
      @Semantics.amount.currencyCode: 'CukyField'
      _salesmove.PricePerUnit,
      @Semantics.amount.currencyCode: 'CukyField'
      DisAmt,
      @Semantics.amount.currencyCode: 'CukyField'
      rfndamt,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      RfndQty,
      EffDate,
      EffTime,
      PatName,
      ZbillSetlmnt,
      Cuky,
      UnitField,
      _salesmove,
      /* Associations */
      _rfnd
}
