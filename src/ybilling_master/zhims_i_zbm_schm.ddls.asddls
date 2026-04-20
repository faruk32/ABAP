@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_SCHM'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBM_SCHM as select from zbm_schm
  composition [*] of ZHIMS_I_ZBM_SCHM_ITEM as _child
{
    key scheme as Scheme,
    applicabile as Applicabile,
    card as Card,
    fromdt as Fromdt,
    todt as Todt,
    zcreatedby as Zcreatedby,
    zcreatedat as Zcreatedat,
    zchngdby as Zchngdby,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
    _child
}
