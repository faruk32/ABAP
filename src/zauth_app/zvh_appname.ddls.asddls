@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Application'
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_APPNAME
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZAPPNAME' )

{
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      @ObjectModel.text.element: [ 'text' ]
      value_low,
      text



}
