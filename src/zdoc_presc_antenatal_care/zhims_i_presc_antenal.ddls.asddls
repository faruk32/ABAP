@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'OPD Antenatal'

define root view entity ZHIMS_I_PRESC_ANTENAL
  as select from zpresc_antenatal    as antenatal

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = antenatal.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [1..*] of ZHIMS_I_PRESC_ANTENAL_I as _anitem
  composition [*] of zhims_i_presc_antenal_m    as _antenal
{
  key antenatal.zuid              as Zuid,
  key antenatal.opd_bill          as OpdBill,
      antenatal.predata           as predata,
      antenatal.patientname       as Patientname,
      antenatal.payername         as Payername,
      antenatal.gender            as Gender,
      antenatal.age               as Age,
      antenatal.age_unit          as AgeUnit,
      antenatal.patientid         as Patientid,
      antenatal.opddate           as Opddate,
      antenatal.doctorname        as Doctorname,
      antenatal.doctorid          as Doctorid,
      antenatal.chief_comp        as ChiefComp,
      antenatal.hist_prst_ill     as HistPrstIll,
      antenatal.married_years     as MarriedYears,
      antenatal.consanguinity     as Consanguinity,
      antenatal.menstural_hist    as MensturalHist,
      antenatal.menstural_reg     as MensturalReg,
      antenatal.lmp               as Lmp,
      antenatal.edd               as Edd,
      antenatal.final_edd         as FinalEdd,
      antenatal.obstetric_hist    as Obstetrichist,
      antenatal.hypothyroidism    as Hypothyroidism,
      antenatal.hyperthyroidism   as Hyperthyroidism,
      antenatal.hypertension      as Hypertension,
      antenatal.diabetes          as Diabetes,
      antenatal.pet               as Pet,
      antenatal.anaemia           as Anaemia,
      antenatal.rh_incom          as RhIncom,
      antenatal.pre_lscs          as PreLscs,
      antenatal.gestational_hyper as GestationalHyper,
      antenatal.boh               as Boh,
      antenatal.obesity           as Obesity,
      antenatal.twins_ml          as TwinsMl,
      antenatal.fertility_trt     as FertilityTrt,
      antenatal.ptl_labour        as PtlLabour,
      antenatal.oth               as Oth,
      antenatal.pain_scrn         as PainScrn,
      antenatal.pain_score        as PainScore,
      antenatal.pain_manage       as PainManage,
      antenatal.past_med_hist     as PastMedHist,
      antenatal.family_hist       as FamilyHist,
      antenatal.social_hist       as SocialHist,
      antenatal.curr_medi         as CurrMedi,
      antenatal.phy_bp            as PhyBp,
      antenatal.phy_temp          as PhyTemp,
      antenatal.phy_resp          as PhyResp,
      antenatal.phy_pulse         as PhyPulse,
      antenatal.phy_rhythm        as PhyRhythm,
      antenatal.phy_character     as PhyCharacter,
      antenatal.phy_height        as PhyHeight,
      antenatal.phy_weight        as PhyWeight,
      antenatal.phy_bmi           as PhyBmi,
      antenatal.phynote           as Phynote,
      antenatal.gen_apper         as GenApper,
      antenatal.nutition          as Nutition,
      antenatal.prognosis         as Progonosis,
      antenatal.abd_mass          as AbdMass,
      antenatal.abd_hernia        as AbdHernia,
      antenatal.abd_organo        as AbdOrgano,
      antenatal.abd_scar          as AbdScar,
      antenatal.abd_oth           as AbdOth,
      antenatal.breast            as Breast,
      antenatal.ext_gen           as ExtGen,
      antenatal.urethral_meatus   as UrethralMeatus,
      antenatal.urethra           as Urethra,
      antenatal.pre_vaginal       as PreVaginal,
      antenatal.bladder           as Bladder,
      antenatal.uterus            as Uterus,
      antenatal.presentation      as Presentation,
      antenatal.adn_tenderness    as AdnTenderness,
      antenatal.adn_mass          as AdnMass,
      antenatal.anus              as Anus,
      antenatal.digi_rectal       as DigiRectal,
      antenatal.pf_diagnosis      as PfDiagnosis,
      antenatal.treat_inves       as TreatInves,
      antenatal.hos_requir        as HosRequir,
      antenatal.hos_stay          as HosStay,
      antenatal.allergy           as Allergy,
      antenatal.remarks           as Remarks,
      antenatal.followdt          as Followdt,
      antenatal.treat_main        as TreatMain,
      antenatal.zdate             as Zdate,
      antenatal.ztime             as Ztime,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      antenatal.attachment,
      @Semantics.mimeType: true
      antenatal.mimetype,
      antenatal.filename,
      @Semantics.user.createdBy: true
      antenatal.zcreatedby        as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      antenatal.zcreatedat        as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      antenatal.zchangedby        as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      antenatal.zlcllastchanged   as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      antenatal.zlastchanged      as Zlastchanged,
      _anitem,
      _antenal
}
