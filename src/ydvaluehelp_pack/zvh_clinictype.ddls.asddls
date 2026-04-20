@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Clinic Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_CLINICTYPE
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name:'ZBM_CLINIC_TYPE' )
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @Semantics.language: true
      @UI.hidden: true
  key language,
      @UI.hidden: true
      @ObjectModel.text.element: [ 'text' ]
      value_low,
      @ObjectModel.text.element: [ 'value_low' ]
      text
}
