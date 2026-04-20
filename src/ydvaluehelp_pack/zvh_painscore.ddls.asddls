@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pain Score'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity zvh_painscore
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
                 p_domain_name:'ZPAINSCORE')
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      //    @ObjectModel.text.element: [ 'text' ]
//      @UI.hidden: true
      value_low,
      text
}
