@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ENT Prescription'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zhims_c_zent_pres
  provider contract transactional_query
  as projection on zhims_i_zent_pres
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
                  additionalBinding: [{ localElement: 'Patientid', element: 'PATIENTID' , usage: #RESULT },
                                      { localElement: 'Patientname', element: 'PATIENTNAME' , usage: #RESULT },
                                      { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                                      { localElement: 'Age', element: 'Age' , usage: #RESULT },
                                      { localElement: 'AgeUnit', element: 'Age_unit' , usage: #RESULT },
                                      { localElement: 'Payername', element: 'PAYERNAME' , usage: #RESULT } ]},{useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
  
   @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata,
      
      Payerhuid,
      Patientname,
      Payername,
      Gender,
      Age,
      AgeUnit,
      Patientid,
      Opddate,
      Doctorname,
      Doctorid,
      ChiefComp,
      HistPrestIllness,
      allergy,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCREENING', element: 'value_low'},
      distinctValues: true
      }]
      Painscreening,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true
      }]
      Painscore,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINMANAGEMENT', element: 'value_low'},
      distinctValues: true
      }]
      Painmanage,
      MedHist,
      FamHist,
      SocHist,
      CurrMed,
      PhyHr,
      PhyBp,
      PhyResp,
      PhySpo2,
      PhyHeight,
      PhyWeight,
      PhyTemp,
      GenApp,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      HfD,
      HfDt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      PpF,
      PpFt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      SaGl,
      SaGlt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      FaSt,
      FaStt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NoCEar,
      NoCEart,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      EarItching,
      EarItchingt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      EarBlock,
      EarBlockt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      EarPain,
      EarPaint,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      EarDis,
      EarDist,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      HearingImp,
      HearingImpt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Tinnitus,
      Tinnitust,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Vertigo,
      Vertigot,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Lsd,
      LsdT,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NoCNose,
      NoCNoset,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NoseBlock,
      NoseBlockt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NasalDis,
      NasalDist,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NasalBleed,
      NasalBleedt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      PnasalDrip,
      PnasalDript,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Hawking,
      Hawkingt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Dryness,
      Drynesst,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Congestion,
      Congestiont,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Snoring,
      Snoringt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      DefDev,
      DefDevt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Sneezing,
      Sneezingt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      LossOfSmell,
      LossOfSmellt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NoCLarynx,
      NoCLarynxt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      VoiceChange,
      VoiceChanget,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Hoarseness,
      Hoarsenesst,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      BurningThroat,
      BurningThroatt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      BreathDiff,
      BreathDifft,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Aspiration,
      Aspirationt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NoisyBreath,
      NoisyBreatht,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Reflux,
      Refluxt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      NoCOral,
      NoCOralt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Dysphagia,
      Dysphagiat,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Odynophagia,
      Odynophagiat,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      FbSensation,
      FbSensationt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      LiThroat,
      LiThroatt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Halitosis,
      Halitosist,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      Trismus,
      Trismust,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      SpeechDiff,
      SpeechDifft,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      BleedGums,
      BleedGumst,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      DisTaste,
      DisTastet,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      DisSal,
      DisSalt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_CONCERN', element: 'value_low'},
      distinctValues: true
      }]
      SoreThroat,
      SoreThroatt,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_norm', element: 'value_low'},
           distinctValues: true
           },{useForValidation: true}]
      EexaminEar,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      Otoscopic,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      AssmtHearing,
      AbFindEar,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      EiNose,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      InsNmst,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      ExaminMirrorn,
      AbFindNose,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      InsLtg,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      ExaminOropharynx,
      AbFindThroat,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      InspPwps,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      ExaminMirrorl,
      AbFindMouth,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      ExaminNeck,
      @Consumption.valueHelpDefinition: [{ entity:{
         name: 'zvh_norm', element: 'value_low'},
         distinctValues: true
         },{useForValidation: true}]
      ExaminThyroid,
      AbFindNeck,
      Diagnosis,
      Investigation,
      MedAdvice,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_HOSPITALIZATION', element: 'value_low'},
      distinctValues: true
      }]
      Hospitalization,
      Elos,
      Remarks,
      Others,
      Fdate,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      //    @Semantics.user.createdBy: true
      Zcreatedby,
      //    @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      //    @Semantics.user.lastChangedBy: true
      Zchngdby,
      //    @Semantics.user.localInstanceLastChangedBy: true
      Zlcllastchanged,
      //    @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _med : redirected to composition child zhims_c_presc_ent_med
}
