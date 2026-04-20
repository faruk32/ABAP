@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZHIMS_C_PRESC_PSYCH
  provider contract transactional_query
  as projection on ZHIMS_I_PRESC_PSYCH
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
      FetchM,
      Patientname,
      Payername,
      Gender,
      Age,
      AgeUnit,
      Patientid,
      Opddate,
      Doctorname,
      Doctorid,
      Occupation,
      MaritalStatus,
      Education,
      Religion,
      PrimaryLanguage,
      AccompainedBy,
      ChiefComp,
      HistPrstIll,
      allergy,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'ZVH_INFORMANT', element: 'value_low'},
            distinctValues: true
            }]
      Infromant,
      InfromOth,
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
      PersonalHist,
      CurrMedi,
      PhyBp,
      PhyResp,
      PhySpo2,
      PhyHeight,
      PhyWeight,
      PhyTemp,
      GenaralAppear,
      @UI.multiLineText: true
      MexamSpeech,
      @UI.multiLineText: true
      MexamMood,
      @UI.multiLineText: true
      Mthought,
      @UI.multiLineText: true
      MexamThought,
      @UI.multiLineText: true
      MexamAssoc,
      @UI.multiLineText: true
      MexamAbnormal,
      @UI.multiLineText: true
      MexamMemory,
      @UI.multiLineText: true
      MexamOrien,
      @UI.multiLineText: true
      MexamConcern,
      @UI.multiLineText: true
      MexamLanguage,
      @UI.multiLineText: true
      MexamKnowledge,
      @UI.multiLineText: true
      MexamJudgment,
      ProDiagnosis,
      TreatInves,
      TreatMain,
      @Consumption.valueHelpDefinition: [{ entity:{
              name: 'zvh_checkbox', element: 'value_low'},
              distinctValues: true
              }]
      HosRequir,
      HosStay,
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
      _med : redirected to composition child ZHIMS_C_PRESC_PSYCH_MED

}
