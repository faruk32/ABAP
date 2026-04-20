@AbapCatalog.sqlViewName: 'ZVH_PRINT_SUMMS'
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Print Summery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view ZVH_PRINT_SUMM as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
p_domain_name:'ZPRINT_CASE_SUMM')
{
    @UI.hidden: true
    key domain_name,
    @UI.hidden: true
    key value_position,
    @Semantics.language: true
    @UI.hidden: true
    key language,
    @UI.hidden: true
    value_low,
    text
    
}
