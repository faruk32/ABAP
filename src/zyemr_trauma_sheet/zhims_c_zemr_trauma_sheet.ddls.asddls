@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZEMR_TRAUMA_SHEET'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZEMR_TRAUMA_SHEET
  provider contract transactional_query
  as projection on ZHIMS_I_ZEMR_TRAUMA_SHEET
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH

      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_PATIENT_REG', entity.element: 'customerid' ,
      additionalBinding: [
      { localElement: 'Zfname', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
//            { localElement: 'Zmname', element: 'zmname', usage: #FILTER_AND_RESULT },
      { localElement: 'Age', element: 'zage', usage: #FILTER_AND_RESULT },
//            { localElement: 'Zlname', element: 'zlname', usage: #FILTER_AND_RESULT },
      //      { localElement: 'RelPhone', element: 'zmob', usage: #FILTER_AND_RESULT },
      { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT }
      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      //      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid',useForValidation: true,
      //             additionalBinding: [
      //                                 { localElement: 'Admid', element: 'AdmissionId', usage: #FILTER_AND_RESULT },
      //                                 { localElement: 'Zfname', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
      //                                 { localElement: 'Age', element: 'zage', usage: #FILTER_AND_RESULT },
      //      //                                 { localElement: 'Ageunit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
      //                                 { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT },
      //                                 { localElement: 'Bedno', element: 'AllocBed', usage: #FILTER_AND_RESULT }
      //            ]}]
      //      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Patientid,
  key Emrno,
      @UI.hidden: true
      Admid,
      @EndUserText.label: 'Name'
      Zfname,
      @UI.hidden: true
      Zmname,
      @UI.hidden: true
      Zlname,
      Age,
      Gender,
      @UI.hidden: true
      Bedno,
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Admdoc,
      Admdate,
      Admtime,
      //      @Consumption.valueHelpDefinition: [{ entity:{
      //        name: 'ZVH_PRIORITY', element: 'text'},
      //        distinctValues: true
      //        }]
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_EMR_TRIAGE', element: 'value_low'},
        distinctValues: true
        }]
      Priority,
      //Pre-Hospital Data
      Methodarriv,
      Mechinjury,
      Allgdate,
      Allgtime,
      Plcincident,
      @UI.multiLineText: true
      Detmechinjury,
      @UI.multiLineText: true
      Othertreat,
      //Ample History
      Allergies,
      Lmp,
      Lastmeal,
      Lasttetanus,
      @UI.multiLineText: true
      Pastmedhis,
      @UI.multiLineText: true
      Medications,
      //Initial Vitals on Arrival
      Pulse,
      Zbp,
      O2satra,
      Cbglucose,
      Ztemp,
      Painscore,
      Heartsound,
      PlsRCarcodit,
      PlsLCarcodit,
      PlsRRadial,
      PlsLRadial,
      PlsRFemoral,
      PlsLFemoral,
      PlsRBracial,
      PlsLBracial,
      PlsRFoot,
      PlsLFoot,
      PlsRPupils,
      PlsLPupils,
      Airpatent,
      Airprob,
      Artiair,
      Spinecola,
      Consalert,
      Consverbal,
      Conspain,
      Consunrespons,
      Geye,
      Gbstverbal,
      Gbstmotorrspn,
      @UI.multiLineText: true
      Caprefill,
      @UI.multiLineText: true
      Breathing,
      @UI.multiLineText: true
      Extinjury,
      @UI.multiLineText: true
      Logroll,
      //Provisional Diagnosis
      BldCbc,
      BldUrea,
      BldCretin,
      BldAbg,
      BldSopo,
      BldGrp,
      BldClot,
      BldAmy,
      XrayChestap,
      XrayCspineap,
      XrayPelvisap,
      @UI.multiLineText: true
      ProvDiagon,
      @UI.multiLineText: true
      OtherInv,
      //Treatment Plan
      IvCannula,
      FoleyCathe,
      CvLine,
      ChestDrain,
      EtIntrubation,
      NgTube,
      NedleDeco,
      Plaster,
      Thoracotomy,
      Cpr,
      Mlc,
      Name1,
      Name2,
      Name3,
      Name4,
      Name5,
      Name6,
      Disposal,
      Dis1,
      Dis2,
      Dis3,
      Dis4,
      Member1,
      Member2,
      Member3,
      Member1time,
      Member2time,
      Member3time,
      @UI.multiLineText: true
      SeconderySurv,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
            contentDispositionPreference: #INLINE }
      attachment, // Pharmacy Bill Print
      @Semantics.mimeType: true
      mimetype,
      filename,
      //Log Information
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged
}
