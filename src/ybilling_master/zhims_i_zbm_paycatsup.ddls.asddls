@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_PAYCATSUP'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBM_PAYCATSUP as select from zbm_paycatsup
  composition [*] of ZHIMS_I_ZBM_PAYCATSUP_MG as _mgitm
  composition [*] of ZHIMS_I_ZBM_PAYCATSUP_SP as _spitm
  composition [*] of ZHIMS_I_ZBM_PAYCATSUP_PT as _ptitm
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
    _mgitm,
    _spitm,
    _ptitm
}
