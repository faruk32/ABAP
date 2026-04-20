@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Service Material'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@Search.searchable: true
//@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_SER_MAT as select from C_BOMMaterialVH
//association [0..*] to ZI_PAYER_RATE_HD as _payerrate on $projection.Material = _payerrate.Matnr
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
} where ProductType = 'ZSER'
    or ProductType = 'ZOT'
    or ProductType = 'ZPAT'

