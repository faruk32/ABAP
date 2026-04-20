@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment Mode Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS //For Dropdown
define view entity ZVH_PAYMNT_MODE
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name:'ZPAYMNT_MODE' )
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
