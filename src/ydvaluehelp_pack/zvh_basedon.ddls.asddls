@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Based On'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS //For Dropdown
define view entity Zvh_basedOn
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name:'ZBASEDON' )
{
  key domain_name,
  key value_position,
  key language,
      value_low,
      text
}
