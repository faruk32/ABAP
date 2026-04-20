@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Type Of'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
    
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_TYPEOF_IPD
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZTYPEOFIPD')
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      @UI.hidden: true
      value_low,
      @ObjectModel.text.element: [ 'value_low' ]
      text
}
