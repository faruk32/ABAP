@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_PRESC_NEPHRO
  provider contract transactional_query
  as projection on ZHIMS_I_PRESC_NEPHRO
{
  key Zuid,
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_doc_presc', element: 'Opdbill' },
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
           useForValidation: true
                               }]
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
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'zvh_checkbox', element: 'value_low'},
            distinctValues: true,
            useForValidation: true
            }]
      PainScrn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true,
            useForValidation: true
      }]
      PainScore,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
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
      PhyNote,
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
      Appearance,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      MgeScrotum,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      MgePenNm,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      MgeProstNm,
      MgeAbn,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      ChestBreNm,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      ChestShapePnm,
      ChestAbn,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_checkbox', element: 'value_low'},
       distinctValues: true,
           useForValidation: true
       }]
      FgeGentNm,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      FgeDischarge,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      FgeCervix,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      FgeUterus,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true,
            useForValidation: true
        }]
      FgeAdenexa,
      FgeAbn,
      PfDiagnosis,
      Remarks,
      IfOthers,
      FollowDate,
      TreatInves,
      TreatMain,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true,
            useForValidation: true
           }]
      HosRequir,
      HosStay,
      zdate,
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
      _child : redirected to composition child ZHIMS_C_NEPHRO_MED

}
