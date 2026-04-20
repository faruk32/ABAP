@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'help for Pharmacy BILL posting bill + Material document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMAX_POSDATE_with_matdocument
  as select from ZMAX_POSTING_DATE_MATERIAL
  association [*] to I_MaterialDocumentItem_2 as _matdoc on  $projection.Material                = _matdoc.Material
                                                         and $projection.Batch                   = _matdoc.Batch
                                                         and $projection.StorageLocation         = _matdoc.StorageLocation
//                                                         and $projection.ShelfLifeExpirationDate = _matdoc.ShelfLifeExpirationDate
                                                         and $projection.postingdate             = _matdoc.PostingDate
                                                         and $projection.DebitCreditCode         = _matdoc.DebitCreditCode
{
  key Material,
  key _matdoc.MaterialDocument,
  key _matdoc.MaterialDocumentItem,
  key _matdoc.MaterialDocumentYear,
      Batch,
      StorageLocation,
      DebitCreditCode,
//      ShelfLifeExpirationDate,
      postingdate
}
