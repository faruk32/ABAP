@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Max material document item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMAX_MATERIAL_DOCUMENT
  as select from ZMAX_POSDATE_with_matdocument
{

  key max (MaterialDocument) as MaterialDocument,
//  key MaterialDocumentItem,
      postingdate,
      //      MaterialDocumentItem as MAXMaterialDocumentItem,
      Material,
      Batch,
      StorageLocation,
      DebitCreditCode
      //      ShelfLifeExpirationDate
      //      CompanyCodeCurrency
}
group by
  Material,
//  MaterialDocumentItem,
  //  MAXMaterialDocument,
  Batch,
  StorageLocation,
  //  ShelfLifeExpirationDate,
  DebitCreditCode,
  postingdate
//  CompanyCodeCurrency
;
