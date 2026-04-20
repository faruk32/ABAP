@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH Reference Type IPD Consultation Visit'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.resultSet.sizeCategory: #XS
define root view entity ZVH_REFERENCE_TYPE_IPD_DOC
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZREF_TYPE_DOC_VISIT')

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
