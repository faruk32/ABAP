@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'OPD Gyno'

define root view entity ZHIMS_I_PRESC_GYNO
  as select from zpresc_obst_gyno    as gyno

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = gyno.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match City
                                                  or uloc.Location    = ''                -- Blank = All Access
                                                )

  composition [1..*] of ZHIMS_I_GYNO_MED as _child
{
  key gyno.zuid            as Zuid,
  key gyno.opd_bill        as OpdBill,
      gyno.predata,
      gyno.patientname     as Patientname,
      gyno.payername       as Payername,
      gyno.gender          as Gender,
      gyno.age             as Age,
      gyno.age_unit        as AgeUnit,
      gyno.patientid       as Patientid,
      gyno.opddate         as Opddate,
      gyno.doctorname      as Doctorname,
      gyno.doctorid        as Doctorid,
      gyno.chief_comp      as ChiefComp,
      gyno.hist_prst_ill   as HistPrstIll,
      gyno.allergy         as Allergy,
      gyno.menarche        as Menarche,
      gyno.menst_hist      as MenstHist,
      gyno.dysmenorrhea    as Dysmenorrhea,
      gyno.lmp             as Lmp,
      gyno.pap_smear       as PapSmear,
      gyno.contraception   as Contraception,
      gyno.obstetric_hist  as ObstetricHist,
      gyno.previous_delv   as PreviousDelv,
      gyno.abortions       as Abortions,
      gyno.ectopic_preg    as EctopicPreg,
      gyno.molar_preg      as MolarPreg,
      gyno.iufd            as Iufd,
      gyno.lcb             as Lcb,
      gyno.pain_scrn       as PainScrn,
      gyno.pain_score      as PainScore,
      gyno.pain_manage     as PainManage,
      gyno.past_med_hist   as PastMedHist,
      gyno.family_hist     as FamilyHist,
      gyno.social_hist     as SocialHist,
      gyno.curr_medi       as CurrMedi,
      gyno.phy_bp          as PhyBp,
      gyno.phy_temp        as PhyTemp,
      gyno.phy_resp        as PhyResp,
      gyno.phy_pulse       as PhyPulse,
      gyno.phy_rhythm      as PhyRhythm,
      gyno.phy_character   as PhyCharacter,
      gyno.phy_height      as PhyHeight,
      gyno.phy_weight      as PhyWeight,
      gyno.phy_bmi         as PhyBmi,
      gyno.phy_spo2        as PhySpo2,
      gyno.phy_capillary   as PhyCapillary,
      gyno.phy_headcircum  as PhyHeadcircum,
      gyno.phy_bodysurf    as PhyBodysufr,
      gyno.phy_note        as phynote,
      gyno.gen_apper       as GenApper,
      gyno.nutition        as Nutrition,
      gyno.prognosis       as Prognosis,
      gyno.abd_mass        as AbdMass,
      gyno.abd_hernia      as AbdHernia,
      gyno.abd_organo      as AbdOrgano,
      gyno.abd_scar        as AbdScar,
      gyno.abd_oth         as AbdOth,
      gyno.brst_appr       as BrstAppr,
      gyno.brst_tender     as BrstTender,
      gyno.brst_nipple     as BrstNipple,
      gyno.brst_mass       as BrstMass,
      gyno.ext_genitalia   as ExtGenitalia,
      gyno.urethral_meatus as UrethralMeatus,
      gyno.urethra         as Urethra,
      gyno.vagina          as Vagina,
      gyno.cervix          as Cervix,
      gyno.bladder         as Bladder,
      gyno.uterus          as Uterus,
      gyno.adnexa          as Adnexa,
      gyno.anus_perineum   as AnusPerineum,
      gyno.digi_rectal     as DigiRectal,
      gyno.pf_diagnosis    as PfDiagnosis,
      gyno.treat_inves     as TreatInves,
      gyno.hos_requir      as HosRequir,
      gyno.hos_stay        as HosStay,
      gyno.treat_main      as TreatMain,
      gyno.remarks         as Remarks,
      gyno.ifother         as IfOthers,
      gyno.flup_requir     as FollowReq,
      gyno.followdate      as FollowDate,
      gyno.zdate           as Zdate,
      gyno.ztime           as Ztime,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      gyno.attachment,
      @Semantics.mimeType: true
      gyno.mimetype,
      gyno.filename,
      @Semantics.user.createdBy: true
      gyno.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      gyno.zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      gyno.zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      gyno.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      gyno.zlastchanged    as Zlastchanged,

      _child
}
