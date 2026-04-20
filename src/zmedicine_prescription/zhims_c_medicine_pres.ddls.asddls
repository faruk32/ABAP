@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_MEDICINE_PRES
  provider contract transactional_query
  as projection on ZHIMS_I_PRESC_MEDICINE
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },   
                   useForValidation: true }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
        @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata ,
      Patientname,
      Payername,
      Gender,
      Age,
      AgeUnit,
      Patientid,
      Opddate,
      Doctorname,
      Doctorid,
      Payerhuid,
      ChiefComp,
      HistPrestIllness,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      Painscreening,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true
      }]
      Painscore,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Painmanage,
      MedHist,
      FamHist,
      SocHist,
      CurrMed,
      Phypulse,
      Phyhr,
      Phybp,
      Phyresp,
      Physpo2,
      Phytemp,
      Phyheight,
      Phyweight,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      NutritionGood,
      Appearance,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      ConjunctivaePink,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      PtosisAbsent,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Perrla,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Jaundice,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      NoAvNicking,
      Abfeyes,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Noseears,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Dentition,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      PharyngealCong,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      HearingNormal,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      OtoscopyNormal,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      SinusTenderness,
      Abfenmt,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Respiratory,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      PalpationResp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Percussion,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      BreathSounds,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      AdventitiousSounds,
      Abfrespiratory,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      TendernessMassesn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      TrachealShift,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      JvpElevated,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Goitre,
      Abfneck,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Gait,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Cyanosis,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Swelling,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      RomNormal,
      AbfmusculoSkeletal,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      TendernessMassesg,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      BowelSounds,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Ascites,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Organomegaly,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      PrExam,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Hernias,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Scars,
      Abfgastrointestinal,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Peripheral,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Bruits,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Precordial,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      HeartSoundsn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      MurmursClicks,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      EheartSounds,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      VaricoseVeins,
      AbfcardioVascular,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      CranialNerves,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      AtaxiaTremors,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Symmetrical,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Superficial,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Sensory,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      MusclePower,
      Abfneurologic,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      ConsciousAlert,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      OrientedTpp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      MemoryIntact,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      AppropriateAffect,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      MoodEuthymic,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      JudgmentInsight,
      Abfpsychiatric,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      RashesUlcers,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      PalpationSkin,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      TurgorReduced,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      TendernessSkin,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Edema,
      Abfskin,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      CervicalLap,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      AxillaryLap,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      InguinalLap,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      EpitrochlearLap,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      WaldeyersRing,
      Abflymphatics,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Breasts,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      ShapePalpation,
      Abfchest,
      Diagnosis,
      Investigation,
      MedAdvice,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      Hospitalization,
      @UI.hidden: true
      Elos,
      @UI.hidden: true
      Remarks,
      Allergy,
      Others,
      FollowDate,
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
      _med : redirected to composition child ZHIMS_C_GM_MED

}
