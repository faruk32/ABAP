@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Plastic Surgery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_OPD_PLASTIC_SURGERY
  as select from zpresc_plastic      as plastic

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location logic */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = plastic.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [*] of ZHIMS_I_OPD_PLASTIC_SURG_MED as _med
{
  key plastic.zuid,
  key plastic.opd_bill,
      plastic.fetchm as Fetchm,
      plastic.patientname,
      plastic.payername,
      plastic.gender,
      plastic.age,
      plastic.age_unit,
      plastic.patientid,
      plastic.opddate,
      plastic.doctorname,
      plastic.doctorid,
      plastic.chief_comp,
      plastic.hist_prst_ill,
      plastic.allergy,
      plastic.work_injur,
      plastic.acciedent_injur,
      plastic.infromant,
      plastic.infrom_oth,
      plastic.pain_scrn,
      plastic.pain_score,
      plastic.pain_manage,
      plastic.past_med_hist,
      plastic.family_hist,
      plastic.social_hist,
      plastic.curr_medi,
      plastic.phy_bp,
      plastic.phy_temp,
      plastic.phy_resp,
      plastic.phy_height,
      plastic.phy_weight,
      plastic.phy_pulse,
      plastic.phy_rhythm,
      plastic.phy_note,
      plastic.gen_phy_char,
      plastic.gen_pallor,
      plastic.gen_icterus,
      plastic.gen_oedema,
      plastic.gen_clubbing,
      plastic.gen_lymphedema,
      plastic.gen_nutriscreen,
      plastic.nutrition,
      plastic.prognosis,
      plastic.ear_app_norm,
      plastic.ear_app_norm_ab,
      plastic.ear_good_def,
      plastic.ear_good_def_ab,
      plastic.ear_phary_eryth,
      plastic.ear_phary_eryth_ab,
      plastic.neu_cns,
      plastic.neu_cns_ab,
      plastic.neu_sen_defi,
      plastic.neu_sen_defi_ab,
      plastic.neu_dtr,
      plastic.neu_dtr_ab,
      plastic.nec_ten_mess,
      plastic.nec_ten_mess_ab,
      plastic.nec_thry_nod,
      plastic.nec_thry_nod_ab,
      plastic.gas_abdo,
      plastic.gas_abdo_ab,
      plastic.gas_hernias,
      plastic.gas_hernias_ab,
      plastic.gas_heme_occ,
      plastic.gas_heme_occ_ab,
      plastic.eye_pink_corn,
      plastic.eye_pink_corn_ab,
      plastic.eye_perr,
      plastic.eye_perr_ab,
      plastic.eye_fun_av,
      plastic.eye_fun_av_ab,
      plastic.resp_norm,
      plastic.resp_norm_ab,
      plastic.resp_ausc,
      plastic.resp_ausc_ab,
      plastic.resp_perc,
      plastic.resp_perc_ab,
      plastic.musc_ten_mess,
      plastic.musc_ten_mess_ab,
      plastic.musc_thry_nod,
      plastic.musc_thry_nod_ab,
      plastic.skin_rash,
      plastic.skin_rash_ab,
      plastic.skin_tur_temp,
      plastic.skin_tur_temp_ab,
      plastic.exam_local,
      plastic.exam_measu,
      plastic.exam_other,
      plastic.prov_final_dia,
      plastic.treat_inves,
      plastic.treat_main,
      plastic.hos_requir,
      plastic.hos_stay,
      plastic.zdate,
      plastic.ztime,
      plastic.remarks,
      plastic.ifother,
      plastic.followdate,
      plastic.attachment,
      plastic.mimetype,
      plastic.filename,
      @Semantics.user.createdBy: true
      plastic.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      plastic.zcreatedat,
      @Semantics.user.lastChangedBy: true
      plastic.zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      plastic.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      plastic.zlastchanged,
      _med
}
