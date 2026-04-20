@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bill Head Discount'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zi_billhead_discount as select from zbillhead_disc
association to parent ZI_FBILL_HEAD as _parent on  $projection.Mtart = _parent.Mtart
                                    and $projection.Billhead = _parent.Billhead
//                                    and $projection.Subbillhead = _parent.Subbillhead

{
    key mtart as Mtart,
    key billhead as Billhead,
    key subbillhead as Subbillhead,
    key payer as Payer,
    key payeruhid as Payeruhid,
    name as Name,
    discount,
    _parent
}
