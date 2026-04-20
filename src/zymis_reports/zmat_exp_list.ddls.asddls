@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Expiry List'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true

define view entity zmat_exp_list
  as select distinct from I_MaterialDocumentItem_2 as _iMat
    inner join            ZC_Userlocation          as uloc on uloc.user_cb      = $session.user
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
  association [1] to I_CnsldtnSupplierVH  as _vendor on  $projection.Supplier = _vendor.Supplier
  association [1] to I_ProductDescription as _matdes on  $projection.Material = _matdes.Product
  association [1] to ZVH_STOCK_QUANTITY   as _stock  on  $projection.Material        = _stock.Material
                                                     and $projection.Plant           = _stock.Plant
                                                     and $projection.StorageLocation = _stock.StorageLocation
                                                     and $projection.Batch           = _stock.Batch
{

  key     _iMat.MaterialDocumentYear,
          @EndUserText.label: 'Material Document'
  key     _iMat.MaterialDocument,
  key     _iMat.MaterialDocumentItem,
  key     _iMat.Material,
  key     _iMat.Plant,
  key     _iMat.StorageLocation,
  key     _iMat.Batch,
  key     _iMat.Supplier,
  key     _iMat.GoodsMovementType,
          @EndUserText.label: 'Material Description'
  key     _matdes.ProductDescription as Description,
          _iMat.ShelfLifeExpirationDate,
          @Consumption.valueHelpDefinition: [
          { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
          ]
          case _iMat.Plant when 'KL01'
          then 'KOLKATA'
                 when 'SL01'
                 then 'SILIGURI'
                else '' end          as Location,

          //    QuantityInBaseUnit,
          _iMat.MaterialBaseUnit,
          @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
          _stock.total               as InStock,
          //    EntryUnit,
          @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
          _iMat.TotalGoodsMvtAmtInCCCrcy,
          //      get_numeric_value(TotalGoodsMvtAmtInCCCrcy) / get_numeric_value(QuantityInEntryUnit) as Amount,

          _iMat.CompanyCodeCurrency,
          @EndUserText.label: 'Vendor Name'
          _vendor.SupplierName       as VendorName,
          _stock


}
where
       _iMat.Material                > '000000000000000000'
  and  _stock.total                  > 0
  and  _iMat.ShelfLifeExpirationDate > '00000000'
  and(
       _iMat.GoodsMovementType       = '101'
    or _iMat.GoodsMovementType       = '561'
  )
