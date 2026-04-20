@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Paediatrics - Location Restricted'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_PRESC_PAEDIA
  as select from zpresc_paedia as paedia

  /* 1. Restrict to maintained users only */
  inner join ZC_Userlocation     as uloc    on  uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
  inner join ZHIMS_I_PATIENT_REG as pat_reg on  pat_reg.customerid = paedia.patientid

                                            /* 3. Filter Logic */
                                            and (
                                               uloc.Location = pat_reg.zloc_detl -- Match Location
                                               or uloc.Location = ''             -- Blank sees ALL
                                            )

  composition [*] of ZHIMS_I_PRESC_PAEDIA_DOC_MEDC as _med
{
  key paedia.zuid             as Zuid,
  key paedia.opd_bill         as OpdBill,
      paedia.prevdata         as prevdata,
      paedia.patientname      as Patientname,
      paedia.payername        as Payername,
      paedia.gender           as Gender,
      paedia.age              as Age,
      paedia.age_unit         as AgeUnit,
      paedia.patientid        as Patientid,
      paedia.opddate         as Opddate,
      paedia.doctorname       as Doctorname,
      paedia.doctorid         as Doctorid,
      paedia.chief_comp       as ChiefComp,
      paedia.hist_prst_ill    as HistPrstIll,
      paedia.zdate            as Zdate,
      paedia.infromant        as Infromant,
      paedia.infrom_oth       as InfromOth,
      paedia.birth_his        as BirthHis,
      paedia.pre_weeks        as PreWeeks,
      paedia.birth_his_oth    as BirthHisOth,
      paedia.immunization,
      paedia.develop_his,
      paedia.nutition,
      paedia.prognosis,
      paedia.allergy,
      paedia.pain_scrn        as PainScrn,
      paedia.pain_score       as PainScore,
      paedia.pain_manage      as PainManage,
      paedia.past_med_hist    as PastMedHist,
      paedia.family_hist      as FamilyHist,
      paedia.social_hist      as SocialHist,
      paedia.curr_medi        as CurrMedi,
      paedia.phy_hr           as PhyHr,
      paedia.phy_bp           as PhyBp,
      paedia.phy_resp         as PhyResp,
      paedia.phy_spo2         as PhySpo2,
      paedia.phy_height       as PhyHeight,
      paedia.phy_weight       as PhyWeight,
      paedia.phy_temp         as PhyTemp,
      paedia.phynote,
      paedia.nutrition        as Nutrition,
      paedia.app_sick         as AppSick,
      paedia.app_sick_ab      as AppSickAb,
      paedia.app_dys          as AppDys,
      paedia.app_dys_ab       as AppDysAb,
      paedia.app_hyd          as AppHyd,
      paedia.app_hyd_ab       as AppHydAb,
      paedia.app_pallor       as AppPallor,
      paedia.app_pallor_ab    as AppPallorAb,
      paedia.app_nutri_st     as AppNutriSt,
      paedia.app_nutri_st_ab  as AppNutriStAb,
      paedia.gas_abdo         as GasAbdo,
      paedia.gas_abdo_ab      as GasAbdoAb,
      paedia.gas_hernias      as GasHernias,
      paedia.gas_hernias_ab   as GasHerniasAb,
      paedia.gas_enla_live    as GasEnlaLive,
      paedia.gas_enla_live_ab as GasEnlaLiveAb,
      paedia.gas_bowel_so     as GasBowelSo,
      paedia.gas_bowel_so_ab  as GasBowelSoAb,
      paedia.enmt_ears        as EnmtEars,
      paedia.enmt_ears_ab     as EnmtEarsAb,
      paedia.enmt_nose        as EnmtNose,
      paedia.enmt_nose_ab     as EnmtNoseAb,
      paedia.enmt_mouth       as EnmtMouth,
      paedia.enmt_mouth_ab    as EnmtMouthAb,
      paedia.enmt_lips        as EnmtLips,
      paedia.enmt_lips_ab     as EnmtLipsAb,
      paedia.enmt_hear        as EnmtHear,
      paedia.enmt_hear_ab     as EnmtHearAb,
      paedia.card_pulse       as CardPulse,
      paedia.card_pulse_ab    as CardPulseAb,
      paedia.card_cvs         as CardCvs,
      paedia.card_cvs_ab      as CardCvsAb,
      paedia.card_oedema      as CardOedema,
      paedia.card_oedema_ab   as CardOedemaAb,
      paedia.card_clubb       as CardClubb,
      paedia.card_clubb_ab    as CardClubbAb,
      paedia.skin_rash        as SkinRash,
      paedia.skin_rash_ab     as SkinRashAb,
      paedia.skin_palpat      as SkinPalpat,
      paedia.skin_palpat_ab   as SkinPalpatAb,
      paedia.resp_effort      as RespEffort,
      paedia.resp_effort_ab   as RespEffortAb,
      paedia.resp_auscul      as RespAuscul,
      paedia.resp_auscul_ab   as RespAusculAb,
      paedia.resp_percus      as RespPercus,
      paedia.resp_percus_ab   as RespPercusAb,
      paedia.other_find       as OtherFind,
      paedia.diagnosis        as Diagnosis,
      paedia.treat_inves      as TreatInves,
      paedia.treat_main       as TreatMain,
      paedia.hos_requir       as HosRequir,
      paedia.hos_stay         as HosStay,
      paedia.ztime            as Ztime,
      paedia.followdate,
      paedia.remarks,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
        contentDispositionPreference: #INLINE }
      paedia.attachment,
      @Semantics.mimeType: true
      paedia.mimetype,
      paedia.filename,
      @Semantics.user.createdBy: true
      paedia.zcreatedby       as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      paedia.zcreatedat       as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      paedia.zchangedby       as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      paedia.zlcllastchanged  as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      paedia.zlastchanged     as Zlastchanged,
      
      _med
}
