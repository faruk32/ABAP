@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Ophthalmology'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity zopd_i_ophthalmology
  as select from zeye_pres           as eye

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = eye.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match City
                                                  or uloc.Location    = ''                -- Blank = All Access
                                                )

  composition [*] of ZHIMS_I_OPTHALMOLOGY_MED as _med
{
  key eye.zuid,
  key eye.opdbill,
      eye.predata,
      eye.patientname,
      eye.patientid,
      eye.gender,
      eye.zage,
      eye.zage_unit,
      eye.payername,
      eye.doctorname,
      eye.payerhuid,
      eye.zdate,
      eye.chief_comp,
      eye.hist_prest_illness,
      eye.painscreening,
      eye.painscore,
      eye.painmanage,
      eye.zdiabetes,
      eye.zhyper,
      eye.zcad,
      eye.zsurgery,
      eye.zfami_diab,
      eye.zfami_hyper,
      eye.zfami_cad,
      eye.zfami_eye_dise,
      eye.zfami_others,
      eye.zsocial_hist,
      eye.zcurr_medi,
      eye.zphy_hr,
      eye.zphy_bp,
      eye.zphy_rr,
      eye.zphy_temp,
      eye.zphy_ht,
      eye.zphy_wt,
      eye.znutri_good,
      eye.zappearance,
      eye.zappa,
      eye.zorient,
      eye.ziji,
      eye.zphy_abnrmfnd,
      eye.zcni,
      eye.znsd,
      eye.dtris,
      eye.zneoro_abnrmfnd,
      eye.zother_comm,
      eye.zuncorr_re,
      eye.zuncorr_le,
      eye.zcorr_re,
      eye.zcorr_le,
      eye.zvis_acpt,
      eye.zocular_re,
      eye.zocular_le,
      eye.zocular_abnrmfnd,
      eye.zcover_re,
      eye.zcover_le,
      eye.zcover_abnrmfnd,
      eye.zcon_re,
      eye.zcon_le,
      eye.zcon_abnrmfnd,
      eye.zadn_lid_re,
      eye.zadn_lid_le,
      eye.zadn_lg_re,
      eye.zadn_lg_le,
      eye.zadn_lds_re,
      eye.zadn_lds_le,
      eye.zadn_orbit_re,
      eye.zadn_orbit_le,
      eye.zadn_pln_r,
      eye.zadn_pln_l,
      eye.zadn_abnrmfnd,
      eye.zconj_re,
      eye.zconj_le,
      eye.zconj_abnrmfnd,
      eye.zcornea_re,
      eye.zcornea_le,
      eye.zcornea_other_comm,
      eye.zcornea_abnrmfnd,
      eye.zcornea_abnrmfnd2,
      eye.zante_re,
      eye.zante_le,
      eye.zante_abnrmfnd,
      eye.zexam_lris_re,
      eye.zexam_lris_le,
      eye.zexam_pupil_re,
      eye.zexam_pupil_le,
      eye.zexam_abnrmfnd,
      eye.zlens_re,
      eye.zlens_le,
      eye.zlens_other_com,
      eye.zlens_re_abnrmfnd,
      eye.zlens_le_abnrmfnd,
      eye.zintra_pres_re,
      eye.zintra_pres_le,
      eye.zfund_exam,
      eye.zoptic_size_r,
      eye.zoptic_size_l,
      eye.zoptic_appea_r,
      eye.zoptic_appea_l,
      eye.zoptic_nfl_r,
      eye.zoptic_nfl_l,
      eye.zoptic_cd_r,
      eye.zoptic_cd_l,
      eye.zoptic_other_com,
      eye.zoptic_abnrmfnd,
      eye.zretina_ves_re,
      eye.zretina_ves_le,
      eye.zretina_mas_re,
      eye.zretina_mas_le,
      eye.zretina_peri_re,
      eye.zretina_peri_le,
      eye.zretina_other_com,
      eye.zretina_abnrmfnd,
      eye.diagnosis,
      eye.investigation,
      eye.med_advice,
      eye.hospitalization,
      eye.elos,
      eye.remarks,
      eye.allergy,
      eye.others,
      eye.fdate,
      eye.attachment,
      eye.mimetype,
      eye.filename,
      @Semantics.user.createdBy: true
      eye.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      eye.zcreatedat,
      @Semantics.user.lastChangedBy: true
      eye.zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      eye.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      eye.zlastchanged,

      _med
}
