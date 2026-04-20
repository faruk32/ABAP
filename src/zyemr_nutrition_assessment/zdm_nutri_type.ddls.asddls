@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Nutri Type'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDM_NUTRI_TYPE 
as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZDM_NUTRI_TYPE')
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
