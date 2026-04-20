@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DRUGS PRICE'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZDRUGS_PRICE
  as select from zmax_materialitemdocument
  association [1] to I_MaterialDocumentItem_2 as _price on  $projection.MaterialDocument     = _price.MaterialDocument
                                                        and $projection.MaterialDocumentItem = _price.MaterialDocumentItem

  //                                                        and $projection.PostingDate             = _price.PostingDate
                                                        and $projection.Material             = _price.Material
                                                        and $projection.Batch                = _price.Batch
                                                        and $projection.StorageLocation      = _price.StorageLocation
  //                                                        and $projection.ShelfLifeExpirationDate = _price.ShelfLifeExpirationDate
{
  key             MaterialDocument,
  key             MaterialDocumentItem            as MaterialDocumentItem,
  key             MaterialDocumentYear            as MaterialDocumentYear,
  key             Material,
  key             Batch,
  key             StorageLocation,
  key             DebitCreditCode,
                  _price.ShelfLifeExpirationDate,
                  _price.PostingDate              as PostingDate,
                  //                  ShelfLifeExpirationDate,
                  _price.MaterialDocumentItemText as MaterialDocumentItemText,
                  _price.CompanyCodeCurrency,
                  _price
}
