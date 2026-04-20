@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_PAYCATLIM_HD'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBM_PAYCATLIM_HD as select from zbm_paycatlim_hd
  composition [*] of ZHIMS_I_ZBM_PAYCATLIM_I as _child
  {
    key payercat as Payercat,
    key payer as Payer,
    admittedin as Admittedin,
    fromdt as Fromdt,
    todt as Todt,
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
    _child
//    _association_name // Make association public
}
