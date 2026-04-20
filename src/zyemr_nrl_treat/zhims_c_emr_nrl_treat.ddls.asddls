@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Normal Emergency Treatment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_EMR_NRL_TREAT
  provider contract transactional_query
  as projection on ZHIMS_I_EMR_NRL_TREAT
{
      @ObjectModel.text.element: [ 'Patname' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH

      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_PATIENT_REG', entity.element: 'customerid' ,
      additionalBinding: [
      { localElement: 'Patname', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
      { localElement: 'Zadd', element: 'concatenated_add', usage: #FILTER_AND_RESULT },
      { localElement: 'Age', element: 'zage', usage: #FILTER_AND_RESULT },
      { localElement: 'Ageunit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
      { localElement: 'RelPhone', element: 'zmob', usage: #FILTER_AND_RESULT },
      { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT }
      ], useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Patientid,
  key Emrno,
      Patname,
      Age,
      Ageunit,
      Gender,
      Rel,
      RelPhone,
      @UI.multiLineText: true
      Zadd,
      ZrelAdd,
      Zdate,
      Ztime,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      AttendDoc,
      Brought,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{ multipleSelections: false, selectionType: #SINGLE }

      AdmUnd1,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      AdmUnd2,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      AdmUnd3,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      AdmUnd4,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_EMR_CATEGORY', element: 'text'},
        distinctValues: true
         }]
      Category,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_EMR_TRIAGE', element: 'value_low'},
        distinctValues: true
         }]
      Triage,
      Htn,
      Ihd,
      Dm,
      Cva,
      Airway,
      Ztemp,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_TEMP_UNIT', element: 'value_low'},
        distinctValues: true, useForValidation: true
         }]
      @UI.hidden: true
      Zunit,
      Hr,
      Rr,
      Bp,
      Spo2,
      FoodTaken,
      Cvs,
      Pa,
      Chest,
      Gcs,
      Hother,
      Allergy,
      Lmp,
      //    @Search.fuzzinessThreshold: 0.7
      //    @Consumption.valueHelpDefinition: [{ entity:{ name: 'zvh_painscore', element:'text' } }]
      //    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      PainScr,
      BloodAgnt,
      Cbg,
      Cns,
      Others,
      @UI.multiLineText: true
      InstName,
      @UI.multiLineText: true
      ProDiag,
      @UI.multiLineText: true
      Advice,
      @UI.multiLineText: true
      Co,
      @UI.multiLineText: true
      Ho,
      @UI.multiLineText: true
      PastHistory,
      @UI.multiLineText: true
      Medication,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
            contentDispositionPreference: #INLINE }
      attachment, // Pharmacy Bill Print
      @Semantics.mimeType: true
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged
}
