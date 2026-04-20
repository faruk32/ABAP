
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Rounded type VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity zvh_rounded_ty as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name:'ZROUNDED_TYP' )
{
    key domain_name,
    key value_position,
    key language,
    value_low,
    text
}
