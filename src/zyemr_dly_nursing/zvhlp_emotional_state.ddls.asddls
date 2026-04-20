@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Emotional State'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZVHLP_EMOTIONAL_STATE
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T
                 (p_domain_name:'ZDOM_STATE')
{
      @UI.hidden: true    
  key domain_name,
      @UI.hidden: true
  key value_position,
      @Semantics.language: true
      @UI.hidden: true
  key language,
      value_low,
      @UI.hidden: true
      text
} 
