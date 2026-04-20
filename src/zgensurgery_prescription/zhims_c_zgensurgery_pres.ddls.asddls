//@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View Genaral Surgery Pres'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zhims_c_zgensurgery_pres
  provider contract transactional_query
  as projection on zhims_i_zgensurgery_pres
{
  key Zuid,
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_doc_presc', element: 'Opdbill' },
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
           useForValidation: true
                               }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
      Patientname,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      fetchm,
      Payername,
      Gender,
      Age,
      AgeUnit,
      Patientid,
      Opddate,
      Doctorname,
      Payerhuid,
      ChiefComp,
      HistPrestIllness,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCREENING', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Painscreening,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Painscore,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINMANAGEMENT', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Painmanage,
      MedHist,
      FamHist,
      SocHist,
      CurrMed,
      PhyRhythm,
      PhyBp,
      PhyResp,
      PhyTemp,
      PhyHeight,
      PhyWeight,
      PhyPulse,
      PhyNote,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Vitalsign,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_NUTRITION', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Nutrition,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PROGNOSIS', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Prognosis,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Genapp,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Obesity,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Emaciation,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Conversant,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Deformities,
      Abfconstitutional,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      PinkConjun,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      PtosisAbsent,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Jaundice,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Perrla,
      abfeyes,
      Otherseyes,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Ltgn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      OralMucosa,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      SalGlands,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      PharyngealErythema,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Bleeding,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Swellingenmt,
      Othersenmt,
      Abfenmt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      RespiratoryEffort,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      CAuscultation,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      CPercussion,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      PalpationChest,
      Abfrespiratory,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      GenitaliaAbn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      ProstrateEnlarged,
      Abfgenitourinary,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Tender,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Masses,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      TrachialShift,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Thyroid,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Nodules,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Tendernessn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Deglutition,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Bruits,
      Abfneck,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      AbnormalGait,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      DigitalCyanosis,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      WastingMuscle,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Deformity,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      LimitMove,
      Abfmusculoskeletal,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      InsSkin,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Ulcers,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Swellings,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      NailDeformity,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      VaricoseVeins,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Wounds,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      SkinPalpation,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Induration,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      SubcutaneousNodules,
      Abfskin,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      InsBreast,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Symmetry,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      SkinChanges,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      NippleDisc,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      PalpationBreast,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      BreastLump,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Tendernessb,
      Abfbreast,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Neck,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Axillae,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Groin,
      Abflymphatic,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Distension,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Soft,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Mass,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Tendernessa1,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      BowelSounds,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Organomegaly,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Hernia,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Prproctoscopy,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Haemmorrhoids,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Spasm,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Fissure,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Fistula,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Growth,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Tendernessa2,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Blood,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Mucous,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Otherabdomen,
      Abfabdomen,
      Diagnosis,
      Investigation,
      MedAdvice,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_HOSPITALIZATION', element: 'value_low'},
      distinctValues: true,
      useForValidation: true
      }]
      Hospitalization,
      Elos,
      Remarks,
      Allergy,
      Others,
      Fdate,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      _med : redirected to composition child ZHIMS_C_GS_MED
      /* Associations */
      //      _nursing_p.bodypres,
      //      _nursing_p.bodytemp,
      //      _nursing_p.resprate,
      //      _nursing_p.pulse,
      //      _nursing_p.weight,
      //      _nursing_p.height,
      //      _opd.payer,
      //      _opd.patient_id,
      //      _opd.ext_doctor,
      //      _opd.int_doctor,
      //      _opd.vdate,
      //      _opd.zdate,
      //      _patient.zpatient_id,
      //      _patient.customerid,
      //      _patient.pat_name,
      //      _patient.zage,
      //      _patient.zdob,
      //      _patient.zage_unit,
      //      _patient.zgender
}
