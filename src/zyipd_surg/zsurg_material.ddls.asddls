@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material for OT Surgery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSURG_MATERIAL as select from C_BOMMaterialVH
{
    key Material,
    MaterialDescription,
    @UI.hidden: true
    AuthorizationGroup,
    @UI.hidden: true
    Product,
    @UI.hidden: true
    ProductExternalID,
    ProductType,
    ProductGroup,
    /* Associations */
    _ProductGroup_2,
    _ProductType
} where ProductType = 'ZOT'
