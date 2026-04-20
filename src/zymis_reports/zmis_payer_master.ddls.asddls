@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PAYER MASTER'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_PAYER_MASTER
  as select from ZVH_PAYER_UHID
{
  key Payerid,
      @EndUserText.label: 'Payer'
      CustomerName,
      @EndUserText.label: 'Payer Category'
      CustomerAccountGroup
}
