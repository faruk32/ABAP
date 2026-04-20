@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_PRESC_GYNO
  provider contract transactional_query
  as projection on ZHIMS_I_PRESC_GYNO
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
      Allergy,
      Menarche,
      MenstHist,
      Dysmenorrhea,
      Lmp,
      PapSmear,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_checkbox', element: 'value_low'},
       distinctValues: true
       }]
      Contraception,
      ObstetricHist,
      PreviousDelv,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_checkbox', element: 'value_low'},
       distinctValues: true
       }]
      Abortions,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_checkbox', element: 'value_low'},
       distinctValues: true
       }]
      EctopicPreg,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_checkbox', element: 'value_low'},
       distinctValues: true
       }]
      MolarPreg,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_checkbox', element: 'value_low'},
       distinctValues: true
       }]
      Iufd,
      Lcb,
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
      PhySpo2,
      PhyCapillary,
      PhyHeadcircum,
      PhyBodysufr,
      phynote,
      GenApper,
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
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_norm', element: 'value_low'},
        distinctValues: true
        }]
      BrstAppr,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_present', element: 'value_low'},
        distinctValues: true
        }]
      BrstTender,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_present', element: 'value_low'},
        distinctValues: true
        }]
      BrstNipple,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_present', element: 'value_low'},
        distinctValues: true
        }]
      BrstMass,
      ExtGenitalia,
      UrethralMeatus,
      Urethra,
      Vagina,
      Cervix,
      Bladder,
      Uterus,
      Adnexa,
      AnusPerineum,
      DigiRectal,
      PfDiagnosis,
      Remarks,
      IfOthers,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      FollowReq,
      FollowDate,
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
      _child : redirected to composition child ZHIMS_C_GYNO_MED

}
