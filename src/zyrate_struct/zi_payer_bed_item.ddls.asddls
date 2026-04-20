@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payer bed item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_PAYER_BED_ITEM
  as select from zbed_master
  association to parent ZI_PAYER_RATE_HD as _parent on  $projection.Payer = _parent.payer
                                                    and $projection.Uhid  = _parent.uhid
  

{
  key    payer     as Payer,
  key    uhid      as Uhid,
  key    bedid     as Bedid,
  key    slno      as Slno,
         location,
         bedtype   as Bedtype,
         ratetype  as Ratetype,
         cukyfield as Cukyfield,
         @Semantics.amount.currencyCode: 'Cukyfield'
         rate      as Rate,
         disc      as Disc,
         validfo,
         validto,
         zlcllastchanged,
         zlastchanged,
         _parent
}
