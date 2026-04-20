@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of INITIAL TREATMENT FOR READ'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZHIMS_I_ZEMR_INTL_TREAT_READ as select from zemr_intl_treat
association  to parent ZHIMS_I_ZEMR_TREAT_SHEET as _TREATMENT
    on $projection.Patientid = _TREATMENT.Patientid
    and $projection.Episodeid = _TREATMENT.Episodeid
{
    
    key episodeid as Episodeid,
    key patientid as Patientid,
    zfname as Zfname,
    zmname as Zmname,
    zlname as Zlname,
    age as Age,
    gender as Gender,
    bedno as Bedno,
    condoc as Condoc,
    zdate as Zdate,
    ztime as Ztime,
    bed_sore_prev as BedSorePrev,
    ulcer_prophy as UlcerProphy,
    dvt_prophy as DvtProphy,
    infec_cont as InfecCont,
    bowel_bladder as BowelBladder,
    prov_diagnosis as ProvDiagnosis,
    intl_inves as IntlInves,
    nutriton_plan as NutritonPlan,
    plan_care as PlanCare,
    rcnt_opd_inv as RcntOpdInv,
    zcreatedby as Zcreatedby,
    zcreatedat as Zcreatedat,
    zchngdby as Zchngdby,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
    _TREATMENT 
}
