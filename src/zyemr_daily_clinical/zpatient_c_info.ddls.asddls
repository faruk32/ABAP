@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Patient Info'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity ZPATIENT_C_INFO
  provider contract transactional_query
  as projection on ZPATIENT_I_INFO
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key PatientID,
        @EndUserText.label: 'Entry Date'
  key EntryDate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'FullName' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @EndUserText.label: 'Patient Name'
      Name,
      Age,
      Sex,
      UHID,
      InpNum,
      UnderDr,
      NurseSignMorning,
      NurseSignEvening,
      NurseSignNight,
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
      /* Associations */
      _DailyClinical : redirected to composition child ZDAILY_C_CLINICAL
}
