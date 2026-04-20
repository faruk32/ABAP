@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Weight BMI'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_WEIGHT_BMI

as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZDM_WT_BMI')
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
