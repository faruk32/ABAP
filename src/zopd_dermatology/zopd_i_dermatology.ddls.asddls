@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Dermatology'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZOPD_I_DERMATOLOGY
  as select from zdermatology        as dermo

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = dermo.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [*] of ZOPD_I_DERMO_MED as _med

{
  key dermo.zuuid,
  key dermo.opd_bill,
      dermo.predata,
      dermo.patientname,
      dermo.patientid,
      dermo.gender,
      dermo.zage,
      dermo.zage_unit,
      dermo.payername,
      dermo.doctorname,
      dermo.zdate,
      dermo.zchief_comp,
      dermo.zhist_prst_ill,
      dermo.zallregy_pro,
      dermo.zpain_scrn,
      dermo.zpain_score,
      dermo.zpain_mngt,
      dermo.zpain_loc,
      dermo.zpain_dura,
      dermo.zpain_char,
      dermo.zpain_freq,
      dermo.zpast_med_hist,
      dermo.zfamily_hist,
      dermo.zsocial_hist,
      dermo.zcurr_medi,
      dermo.zphy_sbp,
      dermo.zphy_subp,
      dermo.zphy_prr,
      dermo.zphy_res,
      dermo.zphy_temp,
      dermo.zphy_ht,
      dermo.zphy_wt,
      dermo.zphy_bmi,
      dermo.zphy_wc,
      dermo.zphy_rhy,
      dermo.zphy_note,
      dermo.zgap_deve,
      dermo.zgap_nutri,
      dermo.zgap_others,
      dermo.zgap_prg,
      dermo.zrtvs,
      dermo.zwdwn,
      dermo.zcons_abnrmfnd,
      dermo.zdcoc,
      dermo.zextre_abnrmfnd,
      dermo.zappa,
      dermo.zaao,
      dermo.zneu_abnrmfnd,
      dermo.ncal,
      dermo.zeye_abnrmfnd,
      dermo.ztnom,
      dermo.zneck_abnrmfnd,
      dermo.zlym_neck,
      dermo.zlym_axillae,
      dermo.zlym_groin,
      dermo.zlym_abnrmfnd,
      dermo.zacol,
      dermo.zgastro_abnrmfnd,
      dermo.zpepi,
      dermo.zpr,
      dermo.zcard_abnrmfnd,
      dermo.znoom,
      dermo.znltgt,
      dermo.zear_abnrmfnd,
      dermo.zjmn,
      dermo.zmuscu_abnrmfnd,
      dermo.znsbh,
      dermo.znn,
      dermo.zipsst,
      dermo.zhfan,
      dermo.znin,
      dermo.zcbaan,
      dermo.zabn,
      dermo.zggban,
      dermo.zbin,
      dermo.zruein,
      dermo.zluein,
      dermo.zrlein,
      dermo.zllein,
      dermo.zskin_abnrmfnd,
      dermo.zpro_dia,
      dermo.ztreat_inv_pln,
      dermo.ztreat_mlt,
      dermo.ztreat_hosp,
      dermo.ztreat_extm_len,
      dermo.remarks,
      dermo.ifother,
      dermo.followdate,
      dermo.derma_attachment,
      dermo.derma_mimetype,
      dermo.derma_filename,
      @Semantics.user.createdBy: true
      dermo.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      dermo.zcreatedat,
      @Semantics.user.lastChangedBy: true
      dermo.zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      dermo.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      dermo.zlastchanged,
      _med
}
