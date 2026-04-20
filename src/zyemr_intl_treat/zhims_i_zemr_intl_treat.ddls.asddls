@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZEMR_INTL_TREAT'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZEMR_INTL_TREAT as select from zemr_intl_treat
//composition of target_data_source_name as _association_name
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
   @Semantics.user.createdBy: true
    zcreatedby as Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    zcreatedat as Zcreatedat,
    @Semantics.user.lastChangedBy: true
    zchngdby as Zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zlcllastchanged as Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged as Zlastchanged
//    _association_name // Make association public
}
