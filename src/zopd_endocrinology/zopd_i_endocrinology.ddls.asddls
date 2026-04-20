@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Endocrinology'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZOPD_I_ENDOCRINOLOGY
  as select from zopd_endocrino      as endoc

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = endoc.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [*] of ZOPD_I_ENDOCRN_MED as _med
{
  key endoc.zuuid           as Zuuid,
  key endoc.opd_bill        as OpdBill,
      endoc.prev_data       as prev_data,
      endoc.patientname     as Patientname,
      endoc.patientid       as Patientid,
      endoc.gender          as Gender,
      endoc.zage            as Zage,
      endoc.zage_unit       as ZageUnit,
      endoc.payername       as Payername,
      endoc.doctorname,
      endoc.zdate,
      endoc.zchief_comp     as ZchiefComp,
      endoc.zhist_prst_ill  as ZhistPrstIll,
      endoc.zallregy_pro    as zallregypro,
      endoc.zpain_scrn      as ZpainScrn,
      endoc.zpain_score     as ZpainScore,
      endoc.zpain_mngt      as ZpainMngt,
      endoc.zpain_loc       as ZpainLoc,
      endoc.zpain_dura      as ZpainDura,
      endoc.zpain_char      as ZpainChar,
      endoc.zpain_freq      as ZpainFreq,
      endoc.zpast_med_hist  as ZpastMedHist,
      endoc.zfamily_hist    as ZfamilyHist,
      endoc.zsocial_hist    as ZsocialHist,
      endoc.zcurr_medi      as ZcurrMedi,
      endoc.zphy_sbp        as ZphySbp,
      endoc.zphy_subp       as ZphySubp,
      endoc.zphy_prr        as ZphyPrr,
      endoc.zphy_res        as ZphyRes,
      endoc.zphy_temp       as ZphyTemp,
      endoc.zphy_ht         as ZphyHt,
      endoc.zphy_wt         as ZphyWt,
      endoc.zphy_bmi        as ZphyBmi,
      endoc.zphy_wc         as ZphyWc,
      endoc.zphy_rhy        as ZphyRhy,
      endoc.zphy_note       as Zphynote,
      endoc.zgap_deve       as ZgapDeve,
      endoc.zgap_nutri      as ZgapNutri,
      endoc.zgap_others     as ZgapOthers,
      endoc.ztenmas         as Ztenmas,
      endoc.znthon          as Znthon,
      endoc.zneck_abnrm     as ZneckAbnrm,
      endoc.znean           as Znean,
      endoc.zoeeactm        as Zoeeactm,
      endoc.zaoh            as Zaoh,
      endoc.zionmsat        as Zionmsat,
      endoc.zioltag         as Zioltag,
      endoc.zeoo            as Zeoo,
      endoc.zear_abnrm      as ZearAbnrm,
      endoc.ziob            as Ziob,
      endoc.zpobaa          as Zpobaa,
      endoc.zchest_abnrm    as ZchestAbnrm,
      endoc.ziocal          as Ziocal,
      endoc.zeopai          as Zeopai,
      endoc.zoeoodaps       as Zoeoodaps,
      endoc.zeye_abnrm      as ZeyeAbnrm,
      endoc.znre            as Znre,
      endoc.zcta            as Zcta,
      endoc.zctp            as Zctp,
      endoc.zpoc            as Zpoc,
      endoc.zresp_abnrm     as ZrespAbnrm,
      endoc.zngas           as Zngas,
      endoc.zdcoc           as Zdcoc,
      endoc.zrom            as Zrom,
      endoc.zmusc_abnrm     as ZmuscAbnrm,
      endoc.zpoh            as Zpoh,
      endoc.zaohwnoasam     as Zaohwnoasam,
      endoc.zca             as Zca,
      endoc.zaba            as Zaba,
      endoc.zfa             as Zfa,
      endoc.zpp             as Zpp,
      endoc.zeoeav          as Zeoeav,
      endoc.zcardio_abnrm   as ZcardioAbnrm,
      endoc.zappa           as Zappa,
      endoc.zaoo            as Zaoo,
      endoc.zijai           as Zijai,
      endoc.zmi             as Zmi,
      endoc.zpsy_abnrm      as ZpsyAbnrm,
      endoc.zaswnm          as Zaswnm,
      endoc.znoh            as Znoh,
      endoc.zeolas          as Zeolas,
      endoc.zeoaparistpohrm as Zeoaparistpohrm,
      endoc.zossfobtwi      as Zossfobtwi,
      endoc.zgas_abnrm      as ZgasAbnrm,
      endoc.zcni            as Zcni,
      endoc.znosd           as Znosd,
      endoc.zdtris          as Zdtris,
      endoc.zneuro_abnrm    as ZneuroAbnrm,
      endoc.zruol           as Zruol,
      endoc.zntat           as Zntat,
      endoc.zskin_abnrm     as ZskinAbnrm,
      endoc.zpro_dia        as ZproDia,
      endoc.ztreat_inv_pln  as ZtreatInvPln,
      endoc.ztreat_mlt      as ZtreatMlt,
      endoc.ztreat_hosp     as ZtreatHosp,
      endoc.ztreat_extm_len as ZtreatExtmLen,
      endoc.remarks         as Remarks,
      endoc.ifother         as Ifother,
      endoc.followdate      as Followdate,
      endoc.end__attachment as End_Attachment,
      endoc.end_mimetype    as EndMimetype,
      endoc.end_filename    as EndFilename,
      @Semantics.user.createdBy: true
      endoc.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      endoc.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      endoc.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      endoc.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      endoc.zlastchanged    as Zlastchanged,
      _med
}
