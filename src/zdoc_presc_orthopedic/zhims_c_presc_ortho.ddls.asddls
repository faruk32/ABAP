@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_PRESC_ORTHO
  provider contract transactional_query
  as projection on ZHIMS_I_PRESC_ORTHO
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
                useForValidation: true }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
  @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      prevdata,
      Patientname,
      Payername,
      Gender,
      Age,
      AgeUnit,
      Patientid,
      Opddate,
      Doctorname,
      Doctorid,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      InjHist,
      InjHistTxt,
      ChiefComp,
      HistPrstIll,
      allergy,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'zvh_checkbox', element: 'value_low'},
            distinctValues: true
            }]
      PainScrn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true
      }]
      PainScore,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      PainManage,
      PastMedHist,
      FamilyHist,
      SocialHist,
      CurrMedi,
      PhyBp,
      PhyTemp,
      PhyResp,
      PhyPulse,
      PhyHeight,
      PhyWeight,
      PhySpO2,       
      PhyCapbldgluco,
      PhyBmi,        
      PhyHeadcircum, 
      PhyBodysur,    
      PhyPainscore,  
      @UI.multiLineText: true
      PhyNote,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      Nutrition,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      Prognosis,
      GenApper,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SkinInsp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SkinHn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SkinTrunk,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SkinRue,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SkinLue,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SkinRle,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SkinLle,
      SkinAbn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      NpTest,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      NpTendon,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      NpSensation,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      NpOrientation,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      NpMood,
      NpAbn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LmPalp,
      LmAbn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      GaitSta,
      GaitAbn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      HnInsp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      HnMove,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      HnStability,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      HnMuscle,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SrpInsp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SrpMove,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SrpStability,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      SrpMuscle,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RueInsp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RueMove,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RueStability,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RueMuscle,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LueInsp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LueMove,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LueStability,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LueMuscle,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RleInsp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RleMove,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RleStability,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      RleMuscle,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LleInsp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LleMove,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LleStability,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      LleMuscle,
      MusAbn,
      PfDiagnosis,
      TreatInves,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]

      HosRequir,
      HosStay,
      TreatMain,
      Zdate,
      Ztime,
      remarks,
      ifother,
      followdate,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
        contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      _med : redirected to composition child ZHIMS_C_ORTHOPEDIC_MED

}
