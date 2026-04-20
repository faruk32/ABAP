@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_PAYCATSUP_SP'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBM_PAYCATSUP_SP as select from zbm_paycatsup_sp
association to parent ZHIMS_I_ZBM_PAYCATSUP as _header on $projection.Payer = _header.Payer 
                                                        and $projection.Payercat = _header.Payercat
{
    key payercat as Payercat,
    key payer as Payer,
    key itemno as Itemno,
    sarvicepack as Sarvicepack,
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
    _header
}
