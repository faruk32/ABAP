@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payer for OT Structure'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_PAYER_OT_ITEM as select from zot_master
association to parent ZI_PAYER_RATE_HD as _parent on  $projection.Payer = _parent.payer
                                                    and $projection.Uhid  = _parent.uhid
{
    key payer as Payer,
    key uhid as Uhid, 
    key slno as Slno,
    matnr as Matnr,
    bratetype as Bratetype,
    grade as Grade,
    cukyfield as Cukyfield,
    @Semantics.amount.currencyCode :'Cukyfield'
    otcharge as Otcharge,
    @Semantics.amount.currencyCode :'Cukyfield'
    surfees as Surfees,
    @Semantics.amount.currencyCode :'Cukyfield'
    surassfees as Surassfees,
    @Semantics.amount.currencyCode :'Cukyfield'
    anaesthe as Anaesthe,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
    _parent
}
