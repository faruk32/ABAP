@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Requisition Form'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity ZREQUISTION_C_FORM
  provider contract transactional_query
  as projection on ZREQUISTION_I_FORM
{
  key Zuid,
      @EndUserText.label: 'Patient Name'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      PatientName,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @EndUserText.label: 'Patient Code'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      PatientCode,
      @EndUserText.label: 'Age'
      Age,
      @EndUserText.label: 'Sex'
      Sex,
      @EndUserText.label: 'Bed No.'
      BedNum,
      @EndUserText.label: 'Consultant'
      Consultant,
      @EndUserText.label: 'Clinical History with Prov. Diagnosis'
      ClinicalHistory,
      @EndUserText.label: 'USG Whole Abdomen'
      UsgWholeAbd,
      @EndUserText.label: 'USG Upper Abdomen'
      UsgUpperAbd,
      @EndUserText.label: 'USG Lower Abdomen'
      UsgLowerAbd,
      @EndUserText.label: 'USG KUB'
      UsgKub,
      @EndUserText.label: 'USG Pelvis'
      UsgPelvis,
      @EndUserText.label: 'USG Pregnancy'
      UsgPregnancy,
      @EndUserText.label: 'Any Other'
      OtherComment,
      @EndUserText.label: 'Type'
      OtherType,
      @EndUserText.label: 'Comment'
      XrayComment,
      @EndUserText.label: 'Type'
      XrayType,
      @EndUserText.label: 'Comment'
      DopplerComment,
      @EndUserText.label: 'Type'
      DopplerType,
      @EndUserText.label: 'Date'
      EntryDate,
 @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCTOR_INFO', element: 'Doctorid' }, useForValidation: true}]      
      @EndUserText.label: 'Signature of Medical Officer'
      SignDetail,
      @EndUserText.label: 'Remarks'
      RadiologistComment,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }      
      Attachment,
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged
}
