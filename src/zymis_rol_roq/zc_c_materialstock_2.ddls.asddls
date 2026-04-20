@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption CDS for ZC_I_MaterialStock_2'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZC_C_MaterialStock_2
  as select from ZC_I_MaterialStock_2
{
  key Material,
      //    key Plant,
  key StorageLocation,
      MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @Aggregation.default: #SUM
      sum(MatlWrhsStkQtyInMatlBaseUnit) as TotalStockQty

} group by Material,StorageLocation,MaterialBaseUnit;
