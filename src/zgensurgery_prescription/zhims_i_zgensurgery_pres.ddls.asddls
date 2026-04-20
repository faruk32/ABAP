@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'General Surgery Prescription'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity zhims_i_zgensurgery_pres
  as select from zgensurgery_pres    as gs

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location logic */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = gs.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [*] of zhims_i_zopd_GS_med as _med

{
  key gs.zuid                 as Zuid,
  key gs.opd_bill             as OpdBill,
      gs.fetchm,
      gs.patientname          as Patientname,
      gs.payername            as Payername,
      gs.gender               as Gender,
      gs.age                  as Age,
      gs.age_unit             as AgeUnit,
      gs.patientid            as Patientid,
      gs.opddate              as Opddate,
      gs.doctorname           as Doctorname,
      gs.doctorid             as Doctorid,
      gs.payerhuid            as Payerhuid,
      gs.chief_comp           as ChiefComp,
      gs.hist_prest_illness   as HistPrestIllness,
      gs.painscreening        as Painscreening,
      gs.painscore            as Painscore,
      gs.painmanage           as Painmanage,
      gs.med_hist             as MedHist,
      gs.fam_hist             as FamHist,
      gs.soc_hist             as SocHist,
      gs.curr_med             as CurrMed,
      gs.phy_rhythm           as PhyRhythm,
      gs.phy_bp               as PhyBp,
      gs.phy_resp             as PhyResp,
      gs.phy_temp             as PhyTemp,
      gs.phy_height           as PhyHeight,
      gs.phy_weight           as PhyWeight,
      gs.phy_pulse            as PhyPulse,
      gs.phy_note             as PhyNote,
      gs.diagnosis            as Diagnosis,
      gs.investigation        as Investigation,
      gs.med_advice           as MedAdvice,
      gs.vitalsign            as Vitalsign,
      gs.nutrition            as Nutrition,
      gs.prognosis            as Prognosis,
      gs.genapp               as Genapp,
      gs.obesity              as Obesity,
      gs.emaciation           as Emaciation,
      gs.conversant           as Conversant,
      gs.deformities          as Deformities,
      gs.abfconstitutional    as Abfconstitutional,
      gs.pink_conjun          as PinkConjun,
      gs.ptosis_absent        as PtosisAbsent,
      gs.jaundice             as Jaundice,
      gs.perrla               as Perrla,
      gs.abfeyes              as abfeyes,
      gs.otherseyes           as Otherseyes,
      gs.ltgn                 as Ltgn,
      gs.oral_mucosa          as OralMucosa,
      gs.sal_glands           as SalGlands,
      gs.pharyngeal_erythema  as PharyngealErythema,
      gs.bleeding             as Bleeding,
      gs.swellingenmt         as Swellingenmt,
      gs.othersenmt           as Othersenmt,
      gs.abfenmt              as Abfenmt,
      gs.respiratory_effort   as RespiratoryEffort,
      gs.c_auscultation       as CAuscultation,
      gs.c_percussion         as CPercussion,
      gs.palpation_chest      as PalpationChest,
      gs.abfrespiratory       as Abfrespiratory,
      gs.genitalia_abn        as GenitaliaAbn,
      gs.prostrate_enlarged   as ProstrateEnlarged,
      gs.abfgenitourinary     as Abfgenitourinary,
      gs.tender               as Tender,
      gs.masses               as Masses,
      gs.trachial_shift       as TrachialShift,
      gs.thyroid              as Thyroid,
      gs.nodules              as Nodules,
      gs.tendernessn          as Tendernessn,
      gs.deglutition          as Deglutition,
      gs.bruits               as Bruits,
      gs.abfneck              as Abfneck,
      gs.abnormal_gait        as AbnormalGait,
      gs.digital_cyanosis     as DigitalCyanosis,
      gs.wasting_muscle       as WastingMuscle,
      gs.deformity            as Deformity,
      gs.limit_move           as LimitMove,
      gs.abfmusculoskeletal   as Abfmusculoskeletal,
      gs.ins_skin             as InsSkin,
      gs.ulcers               as Ulcers,
      gs.swellings            as Swellings,
      gs.nail_deformity       as NailDeformity,
      gs.varicose_veins       as VaricoseVeins,
      gs.wounds               as Wounds,
      gs.skin_palpation       as SkinPalpation,
      gs.induration           as Induration,
      gs.subcutaneous_nodules as SubcutaneousNodules,
      gs.abfskin              as Abfskin,
      gs.ins_breast           as InsBreast,
      gs.symmetry             as Symmetry,
      gs.skin_changes         as SkinChanges,
      gs.nipple_disc          as NippleDisc,
      gs.palpation_breast     as PalpationBreast,
      gs.breast_lump          as BreastLump,
      gs.tendernessb          as Tendernessb,
      gs.abfbreast            as Abfbreast,
      gs.neck                 as Neck,
      gs.axillae              as Axillae,
      gs.groin                as Groin,
      gs.abflymphatic         as Abflymphatic,
      gs.distension           as Distension,
      gs.soft                 as Soft,
      gs.mass                 as Mass,
      gs.tendernessa1         as Tendernessa1,
      gs.bowel_sounds         as BowelSounds,
      gs.organomegaly         as Organomegaly,
      gs.hernia               as Hernia,
      gs.prproctoscopy        as Prproctoscopy,
      gs.haemmorrhoids        as Haemmorrhoids,
      gs.spasm                as Spasm,
      gs.fissure              as Fissure,
      gs.fistula              as Fistula,
      gs.growth               as Growth,
      gs.tendernessa2         as Tendernessa2,
      gs.blood                as Blood,
      gs.mucous               as Mucous,
      gs.otherabdomen         as Otherabdomen,
      gs.abfabdomen           as Abfabdomen,
      gs.hospitalization      as Hospitalization,
      gs.elos                 as Elos,
      gs.remarks              as Remarks,
      gs.allergy              as Allergy,
      gs.others               as Others,
      gs.fdate                as Fdate,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      gs.attachment           as Attachment,
      @Semantics.mimeType: true
      gs.mimetype             as Mimetype,
      gs.filename             as Filename,
      @Semantics.user.createdBy: true
      gs.zcreatedby           as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      gs.zcreatedat           as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      gs.zchngdby             as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      gs.zlcllastchanged      as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      gs.zlastchanged         as Zlastchanged,

      _med
}
