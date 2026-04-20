@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD Final bill head'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZI_FBILL_HEAD
  as select from zfinalbillhead
  composition [*] of zi_billhead_discount as _child
{

  key    mtart       as Mtart,
  key    billhead    as Billhead,
         matnr       as Matnr,
         matdesc     as Matdesc,
         subbillhead as Subbillhead,
         name        as Name,
         _child
}
