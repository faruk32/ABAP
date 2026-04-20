@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'view of I_MaterialDocumentItem_2 without 701'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_MaterialDocumentItem_2
  as select from I_MaterialDocumentItem_2
{
  key MaterialDocumentYear,
  key MaterialDocument,
  key MaterialDocumentItem,
      Material,
      Plant,
      StorageLocation,
      Batch,
      ShelfLifeExpirationDate,
      ManufactureDate,
      Supplier,
      GoodsMovementType,
      DebitCreditCode,
      PostingDate,
      CompanyCodeCurrency,
      _DebitCreditCode,
      _GoodsMovementType

}where GoodsMovementType != '701'
       and GoodsMovementType != '702'
//       and MaterialDocumentItemText is not initial
