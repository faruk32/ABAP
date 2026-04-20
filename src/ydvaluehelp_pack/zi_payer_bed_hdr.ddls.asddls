@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payer bed header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZI_PAYER_BED_HDR as select from zpayer_rate_hd
// composition  [*] of ZI_PAYER_BED_ITEM as _child
{
    key payer as Payer,
    key uhid as Uhid,
    name as Name,
    zlcllastchanged,
    zlastchanged
//    _child
}
