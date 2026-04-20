@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_PRESC_ANTENAL
  provider contract transactional_query
  as projection on ZHIMS_I_PRESC_ANTENAL
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
        useForValidation: true }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata,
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
      HistPrstIll,
      Allergy, //
      MarriedYears,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Consanguinity,
      MensturalHist,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_menstural', element: 'value_low'},
        distinctValues: true
        }]
      MensturalReg,
      Lmp,
      Edd,
      FinalEdd,
      Obstetrichist,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Hypothyroidism,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Hyperthyroidism,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Hypertension,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Diabetes,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Pet,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Anaemia,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      RhIncom,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      PreLscs,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      GestationalHyper,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Boh,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Obesity,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      TwinsMl,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      FertilityTrt,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      PtlLabour,
      Oth,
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
      PhyRhythm,
      PhyCharacter,
      PhyHeight,
      PhyWeight,
      PhyBmi,
      Phynote,
      GenApper,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      Nutition,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      Progonosis,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]      
      AbdMass,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AbdHernia,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AbdOrgano,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AbdScar,
      AbdOth,
      Breast,
      ExtGen,
      UrethralMeatus,
      Urethra,
      PreVaginal,
      Bladder,
      Uterus,
      Presentation,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AdnTenderness,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AdnMass,
      Anus,
      DigiRectal,
      PfDiagnosis,
      TreatInves,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      HosRequir,
      HosStay,
      TreatMain,
      Remarks,
      Followdt,
      Zdate,
      Ztime,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
        contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      _anitem  : redirected to composition child ZHIMS_C_PRESC_ANTENAL_I,
      _antenal : redirected to composition child ZHIMS_C_PRESC_ANTENAL_M
}
