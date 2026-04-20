@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_PAYRASTR'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBM_PAYRASTR as select from zbm_payrastr
  composition [*] of ZHIMS_I_ZBM_PAYRASTR_BH as  _bhitm
  composition [*] of ZHIMS_I_ZBM_PAYRASTR_BSH as _bshitm
  composition [*] of ZHIMS_I_ZBM_PAYRASTR_SD as  _sditm
{
    key payer as Payer,
    tpacor as Tpacor,
    ratetyp as Ratetyp,
    rate as Rate,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    servcharg as Servcharg,
    service as Service,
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
    _bhitm, 
    _bshitm, 
    _sditm  

}
