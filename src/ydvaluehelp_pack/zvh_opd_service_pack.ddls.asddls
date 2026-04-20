@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for OPD Package'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_OPD_SERVICE_PACK as select from C_BOMMaterialVH
{
       key Material,
    MaterialDescription,
//    _payerrate.Payer as payer,
//    _payerrate.uhid as uhid,
//    _payerrate._child.Rate as Rate,
    @UI.hidden: true
    AuthorizationGroup,
    @UI.hidden: true
    Product,
    @UI.hidden: true
    ProductExternalID,
//    @UI.hidden: true
    ProductType,
//    @UI.hidden: true
    ProductGroup
//    /* Associations */
//    _ProductGroup_2,
//    _ProductType
//_payerrate
}where ProductType = 'ZSER'

