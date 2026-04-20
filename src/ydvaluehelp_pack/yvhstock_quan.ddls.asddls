@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Stock Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVHSTOCK_QUAN 
  as select distinct from I_StockQuantityCurrentValue_2( P_DisplayCurrency  : 'INR' )
{
  key Product,
  key Plant,
  key StorageLocation,
  key Batch,
  key Supplier,
  key SDDocument,
  key SDDocumentItem,
  key WBSElementInternalID,
  key Customer,
  key SpecialStockIdfgStockOwner,
  key InventoryStockType,
  key InventorySpecialStockType,
  key MaterialBaseUnit,
  key Currency,
  DisplayCurrency,
  ValuationAreaType,
  @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
  MatlWrhsStkQtyInMatlBaseUnit,
  @Semantics.amount.currencyCode: 'Currency'
  StockValueInCCCrcy,
  @Semantics.amount.currencyCode: 'DisplayCurrency'
  StockValueInDisplayCurrency,
  ProductGroup,
  ProductType,
  /* Associations */
  _Currency,
  _Customer,
  _InventorySpecialStockType,
  _InventoryStockType,
  _Plant,
  _Product,
  _ProductGroup,
  _ProductType,
  _SpecialStockIdfgStockOwner,
  _StorageLocation,
  _Supplier,
  _UnitOfMeasure
}
   where StorageLocation = 'KLIP'
