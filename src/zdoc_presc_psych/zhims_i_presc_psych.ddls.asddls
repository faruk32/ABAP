@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'OPD Psychiatry'
define root view entity ZHIMS_I_PRESC_PSYCH
  as select from zpresc_psych as psych

  /* 1. Restrict to maintained users only */
  inner join ZC_Userlocation     as uloc    on  uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
  inner join ZHIMS_I_PATIENT_REG as pat_reg on  pat_reg.customerid = psych.patientid

                                            /* 3. Filter Logic */
                                            and (
                                               uloc.Location = pat_reg.zloc_detl -- Match Location
                                               or uloc.Location = ''             -- Blank sees ALL
                                            )

  composition [*] of ZHIMS_I_PRESC_PSYCH_MED as _med
{
  key psych.zuid             as Zuid,
  key psych.opd_bill         as OpdBill,
      psych.fetchm           as FetchM,
      psych.patientname      as Patientname,
      psych.payername        as Payername,
      psych.gender           as Gender,
      psych.age              as Age,
      psych.age_unit         as AgeUnit,
      psych.patientid        as Patientid,
      psych.opddate         as Opddate,
      psych.doctorname       as Doctorname,
      psych.doctorid         as Doctorid,
      psych.occupation       as Occupation,
      psych.marital_status   as MaritalStatus,
      psych.education        as Education,
      psych.religion         as Religion,
      psych.primary_language as PrimaryLanguage,
      psych.accompained_by   as AccompainedBy,
      psych.chief_comp       as ChiefComp,
      psych.hist_prst_ill    as HistPrstIll,
      psych.allergy,
      psych.infromant        as Infromant,
      psych.infrom_oth       as InfromOth,
      psych.pain_scrn        as PainScrn,
      psych.pain_score       as PainScore,
      psych.pain_manage     as PainManage,
      psych.past_med_hist    as PastMedHist,
      psych.family_hist     as FamilyHist,
      psych.social_hist      as SocialHist,
      psych.personal_hist    as PersonalHist,
      psych.curr_medi        as CurrMedi,
      psych.phy_bp           as PhyBp,
      psych.phy_resp         as PhyResp,
      psych.phy_spo2         as PhySpo2,
      psych.phy_height       as PhyHeight,
      psych.phy_weight       as PhyWeight,
      psych.phy_temp         as PhyTemp,
      psych.genaral_appear   as GenaralAppear,
      psych.mexam_speech     as MexamSpeech,
      psych.mexam_mood       as MexamMood,
      psych.mthought         as Mthought,
      psych.mexam_thought    as MexamThought,
      psych.mexam_assoc      as MexamAssoc,
      psych.mexam_abnormal   as MexamAbnormal,
      psych.mexam_memory     as MexamMemory,
      psych.mexam_orien      as MexamOrien,
      psych.mexam_concern    as MexamConcern,
      psych.mexam_language   as MexamLanguage,
      psych.mexam_knowledge  as MexamKnowledge,
      psych.mexam_judgment   as MexamJudgment,
      psych.pro_diagnosis    as ProDiagnosis,
      psych.treat_inves      as TreatInves,
      psych.treat_main       as TreatMain,
      psych.hos_requir       as HosRequir,
      psych.hos_stay         as HosStay,
      psych.zdate            as Zdate,
      psych.ztime            as Ztime,
      psych.remarks,
      psych.ifother,
      psych.followdate,
      psych.attachment       as Attachment,
      psych.mimetype         as Mimetype,
      psych.filename         as Filename,
      @Semantics.user.createdBy: true
      psych.zcreatedby       as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      psych.zcreatedat       as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      psych.zchangedby       as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      psych.zlcllastchanged  as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      psych.zlastchanged     as Zlastchanged,
      _med
}
