@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Neurology Prescription'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_NEUROLOGY_PRES
  as select from zneurology_pres     as neuro

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location logic */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = neuro.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [*] of zhims_i_zopd_neur_med as _med
{
  key neuro.zuid               as Zuid,
  key neuro.opd_bill           as OpdBill,
      neuro.prevdata,
      neuro.payerhuid          as Payerhuid,
      neuro.patientname        as Patientname,
      neuro.payername          as Payername,
      neuro.gender             as Gender,
      neuro.age                as Age,
      neuro.age_unit           as AgeUnit,
      neuro.patientid          as Patientid,
      neuro.opddate            as Opddate,
      neuro.doctorname         as Doctorname,
      neuro.doctorid           as Doctorid,
      neuro.chief_comp         as ChiefComp,
      neuro.hist_prest_illness as HistPrestIllness,
      neuro.painscreening      as Painscreening,
      neuro.painscore          as Painscore,
      neuro.painmanage         as Painmanage,
      neuro.zdate,
      neuro.ztime,
      neuro.med_hist           as MedHist,
      neuro.fam_hist           as FamHist,
      neuro.soc_hist           as SocHist,
      neuro.curr_med           as CurrMed,
      neuro.phy_hr             as PhyHr,
      neuro.phy_bp             as PhyBp,
      neuro.phy_resp           as PhyResp,
      neuro.phy_spo2           as PhySpo2,
      neuro.phy_height         as PhyHeight,
      neuro.phy_weight         as PhyWeight,
      neuro.phy_temp           as PhyTemp,
      neuro.phy_note,
      neuro.nutrition,
      neuro.development,
      neuro.prognosis,
      neuro.appearance         as Appearance,
      neuro.resp_eff           as RespEff,
      neuro.resp_eff_ab        as RespEffAb,
      neuro.resp_aus           as RespAus,
      neuro.resp_aus_ab        as RespAusAb,
      neuro.resp_per           as RespPer,
      neuro.resp_per_ab        as RespPerAb,
      neuro.card_pulse         as CardPulse,
      neuro.card_pulse_ab      as CardPulseAb,
      neuro.card_rrr           as CardRrr,
      neuro.card_rrr_ab        as CardRrrAb,
      neuro.card_peri,
      neuro.card_peri_ab,
      neuro.eye_opth           as EyeOpth,
      neuro.eye_opth_ab        as EyeOpthAb,
      neuro.other_find         as OtherFind,
      neuro.neex_hand          as NeexHand,
      neuro.neex_mental        as NeexMental,
      neuro.neex_gcs           as NeexGcs,
      neuro.neex_eo            as NeexEo,
      neuro.neex_bvr           as NeexBvr,
      neuro.neex_bmr           as NeexBmr,
      neuro.neex_head          as NeexHead,
      neuro.neex_speech        as NeexSpeech,
      neuro.neex_cra_text      as NeexCraText,
      neuro.neex_cra_value     as NeexCraValue,
      neuro.neex_motor         as NeexMotor,
      neuro.neex_invmov        as NeexInvmov,
      neuro.neex_sensor,
      neuro.neex_refd_bicep    as NeexRefdBicep,
      neuro.neex_refd_supina   as NeexRefdSupina,
      neuro.neex_refd_tricep   as NeexRefdTricep,
      neuro.neex_refd_knee     as NeexRefdKnee,
      neuro.neex_refd_ankle    as NeexRefdAnkle,
      neuro.neex_refd_clouns   as NeexRefdClouns,
      neuro.neex_refs_plant    as NeexRefsPlant,
      neuro.neex_refs_abdom    as NeexRefsAbdom,
      neuro.neex_refpath       as NeexRefpath,
      neuro.neex_coord         as NeexCoord,
      neuro.neex_spine         as NeexSpine,
      neuro.neex_gait          as NeexGait,
      neuro.neex_per_ans       as NeexPerAns,
      neuro.neex_meni_irr      as NeexMeniIrr,
      neuro.mus_gait           as MusGait,
      neuro.mus_strength       as MusStrength,
      neuro.mus_tone           as MusTone,
      neuro.diagnosis          as Diagnosis,
      neuro.investigation      as Investigation,
      neuro.med_advice         as MedAdvice,
      neuro.hospitalization    as Hospitalization,
      neuro.elos               as Elos,
      neuro.remarks            as Remarks,
      neuro.others             as Others,
      neuro.fdate              as Fdate,
      neuro.allergy            as Allergy,
      neuro.attachment         as Attachment,
      neuro.mimetype           as Mimetype,
      neuro.filename           as Filename,
      @Semantics.user.createdBy: true
      neuro.zcreatedby         as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      neuro.zcreatedat         as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      neuro.zchngdby           as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      neuro.zlcllastchanged    as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      neuro.zlastchanged       as Zlastchanged,

      _med
}
