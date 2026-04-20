@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS For Pharmacy Sales Move'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true

define view entity ZMIS_PHARMACY_SALE_MOVE
  as select from I_MaterialDocumentItem_2 as _iMat
    inner join   ZC_Userlocation          as uloc on uloc.user_cb      = $session.user
                                                  and(
                                                    (
                                                      uloc.Loc         = _iMat.Plant
                                                    )
                                                    or

                                                    (
                                                      uloc.Loc         = ''
                                                      and(

                                                        _iMat.Plant    = 'KL01'
                                                        or _iMat.Plant = 'SL01'
                                                      )
                                                    )
                                                  )
  association [1] to I_CnsldtnSupplierVH    as _VENDOR     on  $projection.Supplier    = _VENDOR.Supplier
  association [1] to ZVH_CLOSING_STOCK      as _closestock on  $projection.Material    = _closestock.Material
                                                           and $projection.PostingDate = _closestock.MatlDocLatestPostgDate
                                                           and _closestock.total       > 0
  association [1] to ZVH_MOVMENT_QTY        as _movqty     on  $projection.Material          = _movqty.Material
                                                           and $projection.PostingDate       = _movqty.PostingDate
                                                           and $projection.GoodsMovementType = _movqty.GoodsMovementType
                                                           and $projection.MaterialBaseUnit  = _movqty.MaterialBaseUnit
                                                           and $projection.OrderPriceUnit    = _movqty.OrderPriceUnit
                                                           and $projection.Supplier          = _movqty.Supplier
  association [1] to ZVH_PHAR_REFUND_QTY    as _rfndqty    on  $projection.Material    = _rfndqty.Drug
                                                           and $projection.PostingDate = _rfndqty.rdate
  association [1] to C_BOMMaterialVH        as _desc       on  $projection.Material    = _desc.Material
  association [1] to C_PurchaseOrderItemDEX as _ppunit     on  $projection.Material          = _ppunit.Material
                                                           and $projection.PurchaseOrder     = _ppunit.PurchaseOrder
                                                           and $projection.PurchaseOrderItem = _ppunit.PurchaseOrderItem
                                                           and $projection.Supplier          = _ppunit.Supplier
{
  key    _iMat.MaterialDocumentYear,
  key    _iMat.MaterialDocument,
  key    _iMat.MaterialDocumentItem,
  key    _iMat.Material,
  key    _iMat.PostingDate,
  key    _iMat.Batch,
         @Consumption.valueHelpDefinition: [{entity: { name: 'yvh_movment_type', element: 'value_low' } }]
         @Consumption.filter: {  multipleSelections: true }
  key    _iMat.GoodsMovementType,
  key    _iMat.Supplier,
  key    _iMat.OrderPriceUnit,
  key    _iMat.MaterialBaseUnit,
  key    _iMat.MaterialDocumentItemText,
         @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_STORAGE_LOCATION', element: 'value_low' } }]
         @Consumption.filter: {  multipleSelections: true }
  key    _iMat.StorageLocation,
  key    _iMat.PurchaseOrder,
  key    _iMat.PurchaseOrderItem,
  key    _desc.MaterialDescription      as maktx,
  key    _ppunit.PurchaseOrder          as pp_po,
  key    _ppunit.PurchaseOrderItem      as pp_poit,
         case _iMat.StorageLocation when 'KL01'
                 then 'KOLKATA'
                        when 'SL01'
                        then 'SILIGURI'
                       else '' end      as Location,
         @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
         _movqty.Total_quantitybaseunit as Total_quantitybaseunit,
         _ppunit.PurchaseOrderType,
         @Semantics.quantity.unitOfMeasure: 'OrderPriceUnit'
         _rfndqty.TOTALRFNDQTY          as refundqty,
         @Semantics.quantity.unitOfMeasure: 'OrderPriceUnit'
         _closestock.total              as clsqty,
         _VENDOR.SupplierName           as vendorname,
         @Semantics.quantity.unitOfMeasure: 'OrderPriceUnit'
         _iMat.QtyInPurchaseOrderPriceUnit,
         _ppunit.DocumentCurrency       as ppcuky,
         @Semantics.amount.currencyCode: 'ppcuky'
         _ppunit.NetPriceAmount         as ppunit,
         _VENDOR,
         _closestock,
         _rfndqty,
         _desc,
         _ppunit
}
where
  _iMat.Material is not initial
//  and _ppunit.PurchaseOrderItemText is not initial
//  and StorageLocation is not initial
