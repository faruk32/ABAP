@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'wrapper cds'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_ProductStdVH as select from I_ProductStdVH
{
    key Product,
    ProductExternalID,
    ProductGroup,
    ProductType,
    AuthorizationGroup,
    /* Associations */
    _ProductGroup_2,
    _ProductType,
    _Text
}
