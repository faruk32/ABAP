@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of service package rate hd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_ZBM_SERPART_HD as select from zbm_serpart
composition [*] of ZHIMS_I_ZBM_SERPART_ITEM as _child
{
    key serpack as Serpack,
    rate as Rate,
    payer as Payer,
    tpacor as Tpacor,
    doctor as Doctor,
    clinicty as Clinicty,
    occuty as Occuty,
    bedty as Bedty,
    dept as Dept,
    docty as Docty,
    bookty as Bookty,
    entto as Entto,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zlcllastchanged as Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged as Zlastchanged,
    _child
}
