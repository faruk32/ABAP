@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View ZHIMS_I_IPD_POSTBILL_SPR_HD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_SPR_HD as projection on ZHIMS_I_IPD_POSTBILL_SPR_HD
{
    key adm_id,
    key patientid,
    key sprno,
    key zdate,
    payerdes,
    payer,
    payeruhid,
    admissionid,
    name,
    manualrefno,
    ztime,
    zsystdate,
    zsysttime,
    refby,
    prepareby,
    attachment,
    mimetype,
    filename,
    zcreatedby,
    zcreatedat,
    zchngdby,
    zlcllastchanged,
    zlastchanged,
    /* Associations */
    _ROOT  : redirected to parent ZHIMS_C_IPD_POSTBILL_HD,
    _SPR : redirected to composition child ZHIMS_C_IPD_POSTBILL_SPR
}
