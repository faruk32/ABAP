@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Catheter Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZVH_EMR_SHIFT
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T (p_domain_name : 'ZEMR_SHIFT_DOMA')
{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      //
      @ObjectModel.text.element: [ 'text' ]
      value_low,
      @UI.hidden: true
      text
}
