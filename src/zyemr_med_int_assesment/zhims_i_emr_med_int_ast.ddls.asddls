@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Emergency Medi Intial Ast'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_EMR_MED_INT_AST
  as select from zemr_med_int_ast
  composition [1..*] of ZHIMS_I_EMR_MED_PRE_MED as _premed
  composition [1..*] of ZHIMS_I_EMR_MED_POST_MED as _postmed
{
  key patientid,
  key emrno,
      patname,
      age,
      ageunit,
      gender,
      rel,
      rel_phone,
      zadd,
      zrel_add,
      zdate,
      ztime,
      attend_doc,
      brought,
      adm_und1,
      adm_und2,
      adm_und3,
      adm_und4,
      chief_comp,
      present_history,
      past_history,
      family_history,
      allergy_to,
      gynec_history,
      pulse_rate,
      ztemp,
      rr,
      bp,
      spo2,
      cbg,
      lmp,
      pain_scr,
      cvs,
      rs,
      airway,
      abdomen,
      cns,
      gcs,
      pupils,
      prov_diagnosis,
      food_taken,
      ecg,
      electrolyte,
      cbg_i,
      blood_gases,
      hcg,
      chest,
      trop_i,
      cbc,
      other,
      disposition,
      hother,
      attachment,
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _premed,
      _postmed
}
