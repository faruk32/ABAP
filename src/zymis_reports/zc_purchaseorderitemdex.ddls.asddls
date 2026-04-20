@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'test'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZC_PurchaseOrderItemDEX
  as select from I_PurchaseOrderItemAPI01 as item
{

  key item.PurchaseOrder                            as PurchaseOrder,

  key item.PurchaseOrderItem                        as PurchaseOrderItem,

      item._PurchaseOrder.PurchaseOrderType         as PurchaseOrderType,

      item._PurchaseOrder.Supplier                  as Supplier,

      item._PurchaseOrder.PurchaseOrderDate         as PurchaseOrderDate,

      item.Material                                 as Material,

      item._PurchaseOrder.DocumentCurrency          as cuky,
      item.ManufacturerMaterial                     as ManufacturerMaterial,

      item.PurchaseOrderCategory                    as PurchaseOrderCategory,

      item.PurchasingOrderReason                    as PurchasingOrderReason,

      item.PurchaseOrderItemText                    as PurchaseOrderItemText,

      item.PurchaseOrderItemCategory                as PurchaseOrderItemCategory,

      //      CompanyCode.CompanyCode                          as CompanyCode,

      item.Plant                                    as Plant,

      item.StorageLocation                          as StorageLocation,

      @Semantics.amount.currencyCode: 'cuky'
      item.NetPriceAmount                           as NetPriceAmount,
      cast( item.NetPriceAmount as abap.char(15) )  as PricePerunit,

      @Semantics.amount.currencyCode: 'cuky'
      item.NetAmount                                as NetAmount,


      _PurchaseOrder.PurchasingDocumentDeletionCode as PurchasingDocumentDeletionCode,
      /* Associations */
      item._PurchaseOrder

}
