@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Discharge Summary'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_IPD_DISCH_SUMM
  as select from zipd_discha_summ    as discharge
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = discharge.patient_id
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = pat_reg.zloc_detl
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and pat_reg.zloc_detl = 'KOLKATA'
                                                    or pat_reg.zloc_detl  = 'SILIGURI'
                                                  )
                                                )
  association [1] to I_BusinessUserBasic       as _createdby on $projection.zcreatedby = _createdby.UserID
  association [1] to I_BusinessUserBasic       as _changedby on $projection.zchngdby = _changedby.UserID
  composition [1..*] of ZHIMS_i_IPD_UND_DOC    as _unddoc
  composition [1..*] of ZHIMS_I_IPD_REF_DOC    as _refdoc
  composition [1..*] of ZHIMS_I_IPD_MNG_ICU    as _icu
  composition [1..*] of ZHIMS_I_IPD_DISCH_MED  as _med
  composition [1..*] of ZHIMS_I_IPD_DIS_AFTMED as _aftmed

{
  key discharge.patient_id,
  key discharge.adm_id,
  key discharge.discharge_id,
      discharge.zpatientname,
      discharge.ddate,
      discharge.dtime,
      discharge.pcss,
      discharge.diag,
      discharge.clinical_smry,
      discharge.cond_pat,
      discharge.rest,
      discharge.diet,
      discharge.fluid_intake,
      discharge.other_avc,
      discharge.review,
      discharge.attach,
      discharge.sugg_plan,
      discharge.ot_note,
      discharge.reaofadm,
      discharge.proce,
      discharge.therape,
      discharge.angio,
      discharge.med_pat_copd,
      discharge.card_surg,
      discharge.ortho,
      discharge.surg_append,
      discharge.newborn,
      discharge.peadiatric,
      discharge.gynea,
      discharge.onco,
      discharge.appvd,
      discharge.attachment,
      discharge.mimetype,
      discharge.filename,
      @Semantics.user.createdBy: true
      discharge.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      discharge.zcreatedat,
      @Semantics.user.lastChangedBy: true
      discharge.zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      discharge.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      discharge.zlastchanged,
      _createdby.PersonFullName as createdby,
      _changedby.PersonFullName as changedby,
      _unddoc,
      _refdoc,
      _icu,
      _med,
      _aftmed
}
