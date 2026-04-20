@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Service Cosumables'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory:#XXS
define view entity YVH_SERVICE_CONSUM
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T
                 (p_domain_name:'ZCONSUM' )
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      value_low,
      @UI.hidden: true
      text
}
