@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_SCHRAST_SD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_SCHRAST_SD as projection on ZHIMS_I_ZBM_SCHRAST_SD
{
    key Schemerttyp,
    key Payercat,
    
    key Itemno,
    Payer,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Lowlimit,
    @Semantics.amount.currencyCode: 'CukyField'    
    Upperlimit,
    Points,
    @Semantics.amount.currencyCode: 'CukyField'
    Amount,
    @Semantics.user.createdBy: true
    Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    Zcreatedat,
    @Semantics.user.lastChangedBy: true
    Zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged,
    /* Associations */
    _header : redirected to parent ZHIMS_C_ZBM_SCHRAST
}
