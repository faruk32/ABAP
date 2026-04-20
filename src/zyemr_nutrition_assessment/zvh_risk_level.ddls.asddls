@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Risk level'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZVH_RISK_LEVEL 
as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZDM_RISK_LEVEL')
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      @Semantics.language: true
      @UI.hidden: true
      value_low,
      text
}
