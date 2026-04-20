@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'help for Pharmacy BILL search help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMAX_POSTING_DATE_MATERIAL
  as select from ZI_MaterialDocumentItem_2
{

  key   Material,
        Batch,
        StorageLocation,
//        ShelfLifeExpirationDate,
        DebitCreditCode,
        max(PostingDate) as postingdate
}
group by
  Material,
  Batch,
  StorageLocation,
//  ShelfLifeExpirationDate,
  DebitCreditCode
