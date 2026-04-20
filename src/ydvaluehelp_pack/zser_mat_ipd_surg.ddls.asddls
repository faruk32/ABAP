@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material service group IPD Surgery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSer_Mat_IPD_Surg
  as select from C_BOMMaterialVH

{
  key Material,
      MaterialDescription,
      AuthorizationGroup,
      Product,
      ProductExternalID,
      ProductType,
      ProductGroup,
      /* Associations */
      _ProductGroup_2,
      _ProductType
}where ProductType = 'ZPAT'
