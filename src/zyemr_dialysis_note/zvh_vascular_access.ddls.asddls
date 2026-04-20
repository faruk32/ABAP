@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Vascular Access'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZVH_VASCULAR_ACCESS
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T (p_domain_name : 'ZDM_VASCULAR')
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
