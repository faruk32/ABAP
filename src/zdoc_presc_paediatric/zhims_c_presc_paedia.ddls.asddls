@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_C_PRESC_PAEDIA
  provider contract transactional_query
  as projection on ZHIMS_I_PRESC_PAEDIA
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
            additionalBinding: [{ localElement: 'Patientid', element: 'PATIENTID' , usage: #RESULT },
                                { localElement: 'Patientname', element: 'PATIENTNAME' , usage: #RESULT },
                                { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                                { localElement: 'Age', element: 'Age' , usage: #RESULT },
                                { localElement: 'AgeUnit', element: 'Age_unit' , usage: #RESULT },
                                { localElement: 'Payername', element: 'PAYERNAME' , usage: #RESULT } ]}]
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
      ChiefComp,
      HistPrstIll,
      Zdate,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_INFORMANT', element: 'value_low'},
        distinctValues: true
        }]
      Infromant,
      InfromOth,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_BIRTH_HISTORY', element: 'value_low'},
        distinctValues: true
        }]
      BirthHis,
      PreWeeks,
      BirthHisOth,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_IMMUNIZATION', element: 'value_low'},
        distinctValues: true
        }]
      immunization,
      develop_his,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      prognosis,
      nutition,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'zvh_checkbox', element: 'value_low'},
            distinctValues: true
            }]
      PainScrn,
//      @Consumption.valueHelpDefinition: [{ entity:{
//      name: 'ZVH_PAINSCORE', element: 'value_low'},
//      distinctValues: true
//      }]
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
      PhyHr,
      PhyBp,
      PhyResp,
      PhySpo2,
      PhyHeight,
      PhyWeight,
      PhyTemp,
      phynote,
//      @Consumption.valueHelpDefinition: [{ entity:{
//        name: 'zvh_checkbox', element: 'value_low'},
//        distinctValues: true
//        }]
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      Nutrition,
      allergy,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AppSick,
      AppSickAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AppDys,
      AppDysAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AppHyd,
      AppHydAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AppPallor,
      AppPallorAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      AppNutriSt,
      AppNutriStAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      GasAbdo,
      GasAbdoAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      GasHernias,
      GasHerniasAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      GasEnlaLive,
      GasEnlaLiveAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      GasBowelSo,
      GasBowelSoAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      EnmtEars,
      EnmtEarsAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      EnmtNose,
      EnmtNoseAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      EnmtMouth,
      EnmtMouthAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      EnmtLips,
      EnmtLipsAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      EnmtHear,
      EnmtHearAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      CardPulse,
      CardPulseAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      CardCvs,
      CardCvsAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      CardOedema,
      CardOedemaAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      CardClubb,
      CardClubbAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      SkinRash,
      SkinRashAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      SkinPalpat,
      SkinPalpatAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      RespEffort,
      RespEffortAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      RespAuscul,
      RespAusculAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      RespPercus,
      RespPercusAb,
      OtherFind,
      Diagnosis,
      TreatInves,
      TreatMain,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      HosRequir,
      HosStay,
      Ztime,
      followdate,
      remarks,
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
      _med : redirected to composition child ZHIMS_C_PRESC_PAEDIA_DOC_MEDC

}
