@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Booking category VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS 
define view entity ZVH_BOOKING_CAT as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
p_domain_name:'ZBOOK_CAT')
{
    key domain_name,
    key value_position,
    key language,
    value_low,
    text
}
