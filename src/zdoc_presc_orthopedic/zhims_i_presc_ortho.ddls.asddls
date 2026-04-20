@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Orthopedic Prescription'

define root view entity ZHIMS_I_PRESC_ORTHO
  as select from zpresc_ortho        as ortho

  /* 1. Inner Join ensures only maintained users get data */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join Patient Master to get the Patient's Location */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = ortho.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [*] of ZHIMS_I_OPD_ORTHOPEDIC_MED as _med
{
  key ortho.zuid            as Zuid,
  key ortho.opd_bill        as OpdBill,
      ortho.prevdata        as prevdata,
      ortho.patientname     as Patientname,
      ortho.payername       as Payername,
      ortho.gender          as Gender,
      ortho.age             as Age,
      ortho.age_unit        as AgeUnit,
      ortho.patientid       as Patientid,
      ortho.opddate         as Opddate,
      ortho.doctorname      as Doctorname,
      ortho.doctorid        as Doctorid,
      ortho.inj_hist        as InjHist,
      ortho.inj_hist_txt    as InjHistTxt,
      ortho.chief_comp      as ChiefComp,
      ortho.hist_prst_ill   as HistPrstIll,
      ortho.allergy,
      ortho.pain_scrn       as PainScrn,
      ortho.pain_score      as PainScore,
      ortho.pain_manage     as PainManage,
      ortho.past_med_hist   as PastMedHist,
      ortho.family_hist     as FamilyHist,
      ortho.social_hist     as SocialHist,
      ortho.curr_medi       as CurrMedi,
      ortho.phy_bp          as PhyBp,
      ortho.phy_temp        as PhyTemp,
      ortho.phy_resp        as PhyResp,
      ortho.phy_pulse       as PhyPulse,
      ortho.phy_height      as PhyHeight,
      ortho.phy_weight      as PhyWeight,
      ortho.phy_spo2        as PhySpO2,
      ortho.phy_capbldgluco as PhyCapbldgluco,
      ortho.phy_bmi         as PhyBmi,
      ortho.phy_headcircum  as PhyHeadcircum,
      ortho.phy_bodysur     as PhyBodysur,
      ortho.phy_painscore   as PhyPainscore,
      ortho.phy_note        as PhyNote,
      ortho.nutrition       as Nutrition,
      ortho.prognosis       as Prognosis,
      ortho.gen_apper       as GenApper,
      ortho.skin_insp       as SkinInsp,
      ortho.skin_hn         as SkinHn,
      ortho.skin_trunk      as SkinTrunk,
      ortho.skin_rue        as SkinRue,
      ortho.skin_lue        as SkinLue,
      ortho.skin_rle        as SkinRle,
      ortho.skin_lle        as SkinLle,
      ortho.skin_abn        as SkinAbn,
      ortho.np_test         as NpTest,
      ortho.np_tendon       as NpTendon,
      ortho.np_sensation    as NpSensation,
      ortho.np_orientation  as NpOrientation,
      ortho.np_mood         as NpMood,
      ortho.np_abn          as NpAbn,
      ortho.lm_palp         as LmPalp,
      ortho.lm_abn          as LmAbn,
      ortho.gait_sta        as GaitSta,
      ortho.gait_abn        as GaitAbn,
      ortho.hn_insp         as HnInsp,
      ortho.hn_move         as HnMove,
      ortho.hn_stability    as HnStability,
      ortho.hn_muscle       as HnMuscle,
      ortho.srp_insp        as SrpInsp,
      ortho.srp_move        as SrpMove,
      ortho.srp_stability   as SrpStability,
      ortho.srp_muscle      as SrpMuscle,
      ortho.rue_insp        as RueInsp,
      ortho.rue_move        as RueMove,
      ortho.rue_stability   as RueStability,
      ortho.rue_muscle      as RueMuscle,
      ortho.lue_insp        as LueInsp,
      ortho.lue_move        as LueMove,
      ortho.lue_stability   as LueStability,
      ortho.lue_muscle      as LueMuscle,
      ortho.rle_insp        as RleInsp,
      ortho.rle_move        as RleMove,
      ortho.rle_stability   as RleStability,
      ortho.rle_muscle      as RleMuscle,
      ortho.lle_insp        as LleInsp,
      ortho.lle_move        as LleMove,
      ortho.lle_stability   as LleStability,
      ortho.lle_muscle      as LleMuscle,
      ortho.mus_abn         as MusAbn,
      ortho.pf_diagnosis    as PfDiagnosis,
      ortho.treat_inves     as TreatInves,
      ortho.hos_requir      as HosRequir,
      ortho.hos_stay        as HosStay,
      ortho.treat_main      as TreatMain,
      ortho.zdate           as Zdate,
      ortho.ztime           as Ztime,
      ortho.remarks,
      ortho.ifother,
      ortho.followdate,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      ortho.attachment      as Attachment,
      @Semantics.mimeType: true
      ortho.mimetype        as Mimetype,
      ortho.filename        as Filename,
      @Semantics.user.createdBy: true
      ortho.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      ortho.zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      ortho.zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      ortho.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      ortho.zlastchanged    as Zlastchanged,

      _med

}
