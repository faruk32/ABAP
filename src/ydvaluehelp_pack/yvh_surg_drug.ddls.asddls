@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Surgery Drug'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity YVH_SURG_DRUG
  as select distinct from ZVH_STOCK_QUANTITY
  association [1] to I_MaterialDocumentItem_2 as _MATERIAL on  $projection.Material = _MATERIAL.Material
                                                           and $projection.Batch    = _MATERIAL.Batch
  association [1] to I_ProductText            as _Text     on  $projection.Material = _Text.Product


{
  key        Plant,
  key        StorageLocation,
             //            @UI.hidden: true
             @EndUserText.label: 'Medicine No'
             @Search.defaultSearchElement: true
             @Search.fuzzinessThreshold: 0.7
             @Search.ranking: #HIGH
  key        Material,
             @Search.defaultSearchElement: true
             @Search.fuzzinessThreshold: 0.7
             @Search.ranking: #HIGH
             @EndUserText.label: 'Batch'
             @UI.selectionField: [{ position: 30 }]
             @UI.fieldGroup: [{ position: 30, label: 'Batch' }]
             @UI.identification: [{ position: 30 }]
  key        Batch,
             @EndUserText.label: 'Expiry Date'
  key        _MATERIAL.ShelfLifeExpirationDate  as Expdate,

             @Search.defaultSearchElement: true
             @Search.fuzzinessThreshold: 0.7
             @Search.ranking: #HIGH
             @EndUserText.label: 'Drug'
             @UI.selectionField: [{ position: 10 }]
             @UI.fieldGroup: [{ position: 10, label: 'Drug' }]
             @UI.identification: [{ position: 10 }]
  key        _Text.ProductName                  as Description,

             @UI.hidden: true
             MaterialBaseUnit,

             @EndUserText.label: 'Stock Quantity'
//             @UI.lineItem: [{position: 11, label: 'Stock Quantity', importance: #HIGH } ]
//             @UI.selectionField: [{ position: 11 }]
//             @UI.fieldGroup: [{ position: 11, label: 'Stock Quantity', importance: #HIGH }]
//             @UI.identification: [{ position: 11 }]

             @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
             total                              as Qty,

             _MATERIAL.CompanyCodeCurrency      as CUKY,

             @EndUserText.label: 'Price'
             _MATERIAL.MaterialDocumentItemText as Price,


             _MATERIAL,
             _Text

}
where
      StorageLocation                    = 'KLIP'
  and _MATERIAL.MaterialDocumentItemText is not initial
  and total                              > 0
