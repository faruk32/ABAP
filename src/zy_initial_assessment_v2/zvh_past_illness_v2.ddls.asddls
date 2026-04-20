@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Past Illness Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_PAST_ILLNESS_v2
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZPAST_ILL_OPT_V2')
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
