@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payer Dropdown'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_PAYER_DROPDOWN
  as select from zpayer_rate_hd
{
      @ObjectModel.text.element: [ 'Uhid' ]
  key payer as Payer,
      @UI.hidden: true
  key uhid  as Uhid,
      @UI.hidden: true
      name  as Name

}
