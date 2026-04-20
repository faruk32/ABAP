@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Emr Med Intial Assessment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_EMR_MED_INT_AST
  provider contract transactional_query
  as projection on ZHIMS_I_EMR_MED_INT_AST
{
      //      @ObjectModel.text.element: [ 'Patname' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH

      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_PATIENT_REG', entity.element: 'customerid' ,
      additionalBinding:[
      { localElement: 'patname', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
      { localElement: 'age', element: 'zage', usage: #FILTER_AND_RESULT },
      { localElement: 'ageunit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
      { localElement: 'rel_phone', element: 'zmob', usage: #FILTER_AND_RESULT },
      { localElement: 'gender', element: 'zgender', usage: #FILTER_AND_RESULT },
      { localElement: 'zadd', element: 'concatenated_add', usage: #FILTER_AND_RESULT }
      ], useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key patientid,
  key emrno,
      @EndUserText.label: 'Patient Name'
      patname,
      age,
      ageunit,
      gender,
      rel,
      rel_phone,
      zadd,
      zrel_add,
      zdate,
      ztime,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      attend_doc,
      brought,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{ multipleSelections: false, selectionType: #SINGLE }
      adm_und1,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      adm_und2,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      adm_und3,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      adm_und4,
      @UI.multiLineText: true
      chief_comp,
      @UI.multiLineText: true
      present_history,
      @UI.multiLineText: true
      past_history,
      @UI.multiLineText: true
      family_history,
      @UI.multiLineText: true
      allergy_to,
      @UI.multiLineText: true
      gynec_history,

      pulse_rate,
      ztemp,
      rr,
      bp,
      spo2,
      cbg,
      lmp,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAINSCORE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      pain_scr,
      cvs,
      rs,
      airway,
      abdomen,
      cns,
      gcs,
      pupils,
      @UI.multiLineText: true
      prov_diagnosis,
      @UI.multiLineText: true
      food_taken,
      @UI.multiLineText: true
      ecg,
      @UI.multiLineText: true
      electrolyte,
      @UI.multiLineText: true
      cbg_i,
      @UI.multiLineText: true
      blood_gases,
      @UI.multiLineText: true
      hcg,
      @UI.multiLineText: true
      chest,
      @UI.multiLineText: true
      trop_i,
      @UI.multiLineText: true
      cbc,
      @UI.multiLineText: true
      other,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DISPOSITION', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      disposition,
      @UI.multiLineText: true
      hother,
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
      Zlastchanged,
      /* Associations */
      _postmed : redirected to composition child ZHIMS_C_EMR_MED_POST_MED,
      _premed  : redirected to composition child ZHIMS_C_EMR_MED_PRE_MED
}
