@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Cardiology - Location Restricted'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZOPD_I_CARDIOLOGY
  as select from zcardiology         as cardio

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = cardio.patientid

    /* 3. Filtering Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match City
                                                  or uloc.Location    = ''                -- Blank = All Access
                                                )

  composition [*] of ZOPD_I_CARDIO_MEDICINE as _parent
{
  key cardio.zuuid                as Zuuid,
  key cardio.opd_bill             as OpdBill,
      cardio.predata              as predata,
      cardio.patientname          as PatientName,
      cardio.patientid            as ZpatientId,
      cardio.gender               as Gender,
      cardio.zage                 as Zage,
      cardio.zage_unit            as ZageUnit,
      cardio.payername            as PayerName,
      cardio.doctorname,
      cardio.zbilldate,
      cardio.zchief_comp          as ZchiefComp,
      cardio.zhist_prst_ill       as ZhistPrstIll,
      cardio.zpain_scrn           as ZpainScrn,
      cardio.zpain_score          as ZpainScore,
      cardio.zpain_mngt           as ZpainMngt,
      cardio.zpain_loc            as ZpainLoc,
      cardio.zpain_dura           as ZpainDura,
      cardio.zpain_char           as ZpainChar,
      cardio.zpain_freq           as ZpainFreq,
      cardio.zpast_med_hist       as ZpastMedHist,
      cardio.zfamily_hist         as ZfamilyHist,
      cardio.zsocial_hist         as ZsocialHist,
      cardio.zallergy             as Zallergy,
      cardio.zcurr_medi           as ZcurrMedi,
      cardio.zphy_sbp             as ZphySbp,
      cardio.zphy_subp            as ZphySubp,
      cardio.zphy_prr             as ZphyPrr,
      cardio.zphy_res             as ZphyRes,
      cardio.zphy_temp            as ZphyTemp,
      cardio.zphy_ht              as ZphyHt,
      cardio.zphy_wt              as ZphyWt,
      cardio.zphy_note            as zphynote,
      cardio.zgap_deve            as ZgapDeve,
      cardio.zgap_nutri           as ZgapNutri,
      cardio.zgap_others          as ZgapOthers,
      cardio.zgap_prognosis       as zgapprognosis,
      cardio.zcard_pal_hrt_norm   as ZcardPalHrtNorm,
      cardio.zcard_pal_hrt_abnrm  as ZcardPalHrtAbnrm,
      cardio.zcadr_aus_hrt_norm   as ZcadrAusHrtNorm,
      cardio.zcadr_aus_hrt_abnrm  as ZcadrAusHrtAbnrm,
      cardio.zcard_mea_bp_norm    as ZcardMeaBpNorm,
      cardio.zcard_mea_bp_abnrm   as ZcardMeaBpAbnrm,
      cardio.zexam_caro_art_norm  as ZexamCaroArtNorm,
      cardio.zexam_caro_art_abnrm as ZexamCaroArtAbnrm,
      cardio.zexam_abdo_aor_norm  as ZexamAbdoAorNorm,
      cardio.zexam_abdo_aor_abnrm as ZexamAbdoAorAbnrm,
      cardio.zexam_femo_art_norm  as ZexamFemoArtNorm,
      cardio.zexam_femo_art_abnrm as ZexamFemoArtAbnrm,
      cardio.zexam_pead_pul_norm  as ZexamPeadPulNorm,
      cardio.zexam_pead_pul_abnrm as ZexamPeadPulAbnrm,
      cardio.zexam_ext_peri_norm  as ZexamExtPeriNorm,
      cardio.zexam_ext_peri_abnrm as ZexamExtPeriAbnrm,
      cardio.zcard_abnrm_fnd      as ZcardAbnrmFnd,
      cardio.zresp_are_norm       as ZrespAreNorm,
      cardio.zresp_are_abnrm      as ZrespAreAbnrm,
      cardio.zresp_aol_norm       as ZrespAolNorm,
      cardio.zresp_aol_abnrm      as ZrespAolAbnrm,
      cardio.zresp_abnrm_fnd      as ZrespAbnrmFnd,
      cardio.zosef                as Zosef,
      cardio.zpro_dia             as ZproDia,
      cardio.ztreat_inv_pln       as ZtreatInvPln,
      cardio.ztreat_mlt           as ZtreatMlt,
      cardio.ztreat_hosp          as ZtreatHosp,
      cardio.ztreat_extm_len      as ZtreatExtmLen,
      cardio.remarks              as Remarks,
      cardio.others               as Others,
      cardio.fdate                as Fdate,
      cardio.card_attachment      as CardAttachment,
      cardio.card_mimetype        as CardMimeType,
      cardio.card_filename        as CardFileName,
      @Semantics.user.createdBy: true
      cardio.zcreatedby           as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      cardio.zcreatedat           as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      cardio.zchngdby             as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      cardio.zlcllastchanged      as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      cardio.zlastchanged         as Zlastchanged,

      _parent
}
