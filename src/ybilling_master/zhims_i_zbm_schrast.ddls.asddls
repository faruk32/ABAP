@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_SCHRAST'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBM_SCHRAST as select from zbm_schrast
composition [*] of ZHIMS_I_ZBM_SCHRAST_BHD as _bhditm
composition [*] of ZHIMS_I_ZBM_SCHRAST_SD as _sditm
//composition of target_data_source_name as _association_name
{
    key schemerttyp as Schemerttyp,
    key payercat as Payercat,
    payer as Payer,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    servcharg as Servcharg,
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
    _bhditm,
    _sditm
//    _association_name // Make association public
}
