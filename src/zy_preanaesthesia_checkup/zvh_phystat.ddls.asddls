@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ASA PHYSTAT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_PHYSTAT 
as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T
                 (p_domain_name:'ZDM_PHY_STAT' )
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @Semantics.language: true
      @UI.hidden: true
  key language,
      @ObjectModel.text.element: ['text']
      value_low,
      @UI.hidden: true
      text
}
