@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD Payment type vh'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZIPD_PAYTYPE as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name:'ZPAYMNT_MODE')
{
    key domain_name,
    key value_position,
    @Semantics.language: true
    key language,
    value_low,
    text
}
