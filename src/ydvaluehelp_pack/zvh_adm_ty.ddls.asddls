@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD adm type vh'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_ADM_TY as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name:'ZADM_TYP')
{
    key domain_name,
    key value_position,
    @Semantics.language: true
    key language,
    value_low,
    text
}
