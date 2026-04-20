@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Released Batch Purchase Price View'
define view entity ZI_BatchPurchPrice
  as select from I_MaterialDocumentItem_2 as _GoodsReceipt

    inner join   I_PurchaseOrderItemAPI01 as _POItem on  _GoodsReceipt.PurchaseOrder     = _POItem.PurchaseOrder
                                                     and _GoodsReceipt.PurchaseOrderItem = _POItem.PurchaseOrderItem

  // Association to Batch Master for Expiry Date
  association [0..1] to I_Batch as _BatchMaster on  _GoodsReceipt.Material = _BatchMaster.Material
                                                and _GoodsReceipt.Batch    = _BatchMaster.Batch
{
  key    max(_GoodsReceipt.MaterialDocument) as materialdocument,
         //  key _GoodsReceipt.MaterialDocumentItem,
         //  key _GoodsReceipt.MaterialDocumentYear,
  key    _GoodsReceipt.Material, // Material Number
  key    _GoodsReceipt.Batch,    // Batch
  key    _GoodsReceipt.StorageLocation,
         @Semantics.amount.currencyCode: 'DocumentCurrency'
         cast(
         division(
         cast(_POItem.NetPriceAmount as abap.dec(15,2)),
         cast(_POItem.NetPriceQuantity as abap.dec(15,2)),
         2
         ) as abap.curr(15,2)
         )                                   as PricePerUnit, // Purchase Price (Actual)
         _POItem.DocumentCurrency, // Currency
         _BatchMaster.ShelfLifeExpirationDate // Expiry Date
}
where
      _GoodsReceipt.GoodsMovementType      = '101' // Standard Goods Receipt
  and _GoodsReceipt.Batch                  is not initial
  and _BatchMaster.ShelfLifeExpirationDate is not initial
group by
  _GoodsReceipt.Material,
  //  _GoodsReceipt.MaterialDocument,
  //  _GoodsReceipt.MaterialDocumentItem,
  //  _GoodsReceipt.MaterialDocumentYear,
  _GoodsReceipt.Batch,
  _GoodsReceipt.Plant,
  _POItem.DocumentCurrency,
  _POItem.NetPriceAmount,
  _BatchMaster.ShelfLifeExpirationDate,
  _GoodsReceipt.StorageLocation,
  _POItem.NetPriceQuantity
