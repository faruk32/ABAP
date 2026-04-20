@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Func Capacity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_FUNC_CAPACITY 
as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZDM_FUNC_CAPACITY')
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
