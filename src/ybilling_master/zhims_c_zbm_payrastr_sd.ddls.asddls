@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYRASTR_SD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_PAYRASTR_SD as projection on ZHIMS_I_ZBM_PAYRASTR_SD
{
    key Payer,
    key Itemno,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Lowlimit,
    @Semantics.amount.currencyCode: 'CukyField'
    Upperlimit,
    Points,
    Disc,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _header : redirected to parent ZHIMS_C_ZBM_PAYRASTR
}
