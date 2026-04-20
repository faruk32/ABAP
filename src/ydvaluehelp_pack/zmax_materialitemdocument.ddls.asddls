@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Max material item document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zmax_materialitemdocument as select from ZMAX_MATERIAL_DOCUMENT

  association [1] to I_MaterialDocumentItem_2 as _price on  $projection.MaterialDocument     = _price.MaterialDocument
//                                                        
                                                        and $projection.Material             = _price.Material
                                                        and $projection.Batch                = _price.Batch
                                                        and $projection.StorageLocation      = _price.StorageLocation
  //                                                   
{
  key             MaterialDocument,
  key            max (_price.MaterialDocumentItem      )      as MaterialDocumentItem,
  key             _price.MaterialDocumentYear     as MaterialDocumentYear,
  key             Material,
  key             Batch,
  key             StorageLocation,
  key             DebitCreditCode,
//                  _price.ShelfLifeExpirationDate,
//                  _price.PostingDate              as PostingDate,
//                  //                  ShelfLifeExpirationDate,
//                  _price.MaterialDocumentItemText as MaterialDocumentItemText,
                  //                  CompanyCodeCurrency,
                  _price
}group by MaterialDocument, Material, Batch, StorageLocation, _price.MaterialDocumentYear, DebitCreditCode 

