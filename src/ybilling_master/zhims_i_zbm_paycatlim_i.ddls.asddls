@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_PAYCATLIM_I'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBM_PAYCATLIM_I as select from zbm_paycatlim_i
 association to parent ZHIMS_I_ZBM_PAYCATLIM_HD as _parent on $projection.Payer = _parent.Payer
                                                           and $projection.Payercat = _parent.Payercat
{
    key payercat as Payercat,
    key payer as Payer,
    key itemno as Itemno,
    billhead as Billhead,
    zday as Zday,
    limit as Limit,
    @Semantics.user.createdBy: true
    zcreatedby as Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    zcreatedat as Zcreatedat,
    @Semantics.user.lastChangedBy: true
    zchngdby as Zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zlcllastchanged as Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged as Zlastchanged,
    _parent
}
