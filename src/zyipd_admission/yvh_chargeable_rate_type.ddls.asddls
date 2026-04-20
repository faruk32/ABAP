@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Vh for Chargeable Rate Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity YVH_CHARGEABLE_RATE_TYPE
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T (p_domain_name:'ZCHGBL_RATE_TYP' )
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      @UI.hidden: true
      value_low,
      text
}
