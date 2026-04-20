@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'P view of INITIAL TREATMENT FOR READ'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZEMR_INTL_TREAT_READ as projection on ZHIMS_I_ZEMR_INTL_TREAT_READ
{
    
    key Episodeid,
    key Patientid,
    Zfname,
    Zmname,
    Zlname,
    Age,
    Gender,
    Bedno,
    Condoc,
    Zdate,
    Ztime,
    BedSorePrev,
    UlcerProphy,
    DvtProphy,
    InfecCont,
    BowelBladder,
    ProvDiagnosis,
    IntlInves,
    NutritonPlan,
    PlanCare,
    RcntOpdInv,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _TREATMENT : redirected to parent ZHIMS_C_ZEMR_TREAT_SHEET
}
