@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Normal Emr Int Treatment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_EMR_NRL_INT_TREAT as select from zemr_nrl_int_tre
{
    key episodeid as Episodeid,
    key patientid as Patientid,
    patname as Patname,
    age as Age,
    ageunit as Ageunit,
    gender as Gender,
    bedno as Bedno,
    consdoc as Consdoc,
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
}
