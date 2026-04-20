@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MOVMENT TYPE QTY'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_MOVMENT_QTY
  as select from I_MaterialDocumentItem_2
{

  key     Material,
  key     PostingDate,
  key     GoodsMovementType,
  key     MaterialBaseUnit,
  key     OrderPriceUnit,
  key     Supplier,
////  key     MaterialDocumentItemText,
//          @Semantics.quantity.unitOfMeasure: 'OrderPriceUnit'
//          QtyInPurchaseOrderPriceUnit,
          @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
          sum(QuantityInBaseUnit) as Total_quantitybaseunit

}
group by

  MaterialBaseUnit,
  GoodsMovementType,
  Material,
  PostingDate,
  Supplier,
  //  DocumentDate,
//  MaterialDocumentItemText,
  OrderPriceUnit
//  QtyInPurchaseOrderPriceUnit
