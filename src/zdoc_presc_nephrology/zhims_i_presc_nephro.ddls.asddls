@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'OPD Nephrology'
define root view entity ZHIMS_I_PRESC_NEPHRO
  as select from zpresc_nephro       as nephro

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = nephro.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [1..*] of ZHIMS_I_NEPHRO_MED as _child
{
  key nephro.zuid            as Zuid,
  key nephro.opd_bill        as OpdBill,
      nephro.predata         as predata,
      nephro.patientname     as Patientname,
      nephro.payername       as Payername,
      nephro.gender          as Gender,
      nephro.age             as Age,
      nephro.age_unit        as AgeUnit,
      nephro.patientid       as Patientid,
      nephro.opddate         as Opddate,
      nephro.doctorname      as Doctorname,
      nephro.doctorid        as Doctorid,
      nephro.chief_comp      as ChiefComp,
      nephro.hist_prst_ill   as HistPrstIll,
      nephro.allergy         as Allergy,
      nephro.pain_scrn       as PainScrn,
      nephro.pain_score      as PainScore,
      nephro.pain_manage     as PainManage,
      nephro.past_med_hist   as PastMedHist,
      nephro.family_hist     as FamilyHist,
      nephro.social_hist     as SocialHist,
      nephro.curr_medi       as CurrMedi,
      nephro.phy_hr          as PhyHr,
      nephro.phy_bp          as PhyBp,
      nephro.phy_resp        as PhyResp,
      nephro.phy_spo2        as PhySpo2,
      nephro.phy_height      as PhyHeight,
      nephro.phy_weight      as PhyWeight,
      nephro.phy_note        as PhyNote,
      nephro.nutrition       as Nutrition,
      nephro.appearance      as Appearance,
      nephro.prognosis       as Prognosis,
      nephro.mge_scrotum     as MgeScrotum,
      nephro.mge_pen_nm      as MgePenNm,
      nephro.mge_prost_nm    as MgeProstNm,
      nephro.mge_abn         as MgeAbn,
      nephro.chest_bre_nm    as ChestBreNm,
      nephro.chest_shape_pnm as ChestShapePnm,
      nephro.chest_abn       as ChestAbn,
      nephro.fge_gent_nm     as FgeGentNm,
      nephro.fge_discharge   as FgeDischarge,
      nephro.fge_cervix      as FgeCervix,
      nephro.fge_uterus      as FgeUterus,
      nephro.fge_adenexa     as FgeAdenexa,
      nephro.fge_abn         as FgeAbn,
      nephro.pf_diagnosis    as PfDiagnosis,
      nephro.treat_inves     as TreatInves,
      nephro.treat_main      as TreatMain,
      nephro.remarks         as Remarks,
      nephro.ifother         as IfOthers,
      nephro.followdate      as FollowDate,
      nephro.hos_requir      as HosRequir,
      nephro.hos_stay        as HosStay,
      nephro.zdate           as zdate,
      nephro.ztime           as Ztime,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
       contentDispositionPreference: #INLINE }
      nephro.attachment,
      @Semantics.mimeType: true
      nephro.mimetype,
      nephro.filename,
      @Semantics.user.createdBy: true
      nephro.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      nephro.zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      nephro.zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      nephro.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      nephro.zlastchanged    as Zlastchanged,

      _child
}
