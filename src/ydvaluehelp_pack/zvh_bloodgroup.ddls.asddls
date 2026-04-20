@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Blood Group VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_BLOODGROUP
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T
                 ( p_domain_name: 'ZBLOODGROUP_DOMA' )
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
         @UI.hidden: true
      @Semantics.language: true
  key language,

      value_low,
       @UI.hidden: true
      text
}
