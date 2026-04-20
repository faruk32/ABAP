@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Merchant Bank details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS 
define view entity ZVH_MER_BANK as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( 
p_domain_name:'ZMERCHANT_BANK' )
{
    @UI.hidden: true
    key domain_name,
    @UI.hidden: true
    key value_position,
    @Semantics.language: true
    @UI.hidden: true
    key language,
    value_low,
    @UI.hidden: true
    text
}
