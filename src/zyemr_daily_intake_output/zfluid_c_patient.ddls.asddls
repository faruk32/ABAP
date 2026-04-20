@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption root view  Intake Ouput app'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity zfluid_c_patient
  provider contract transactional_query
  as projection on zfluid_i_patient
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key PatientID,
  key EntryDate,
      adm_id,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'FullName' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @EndUserText.label: 'Patient Name'
      Name,
      Age,
      Sex,
      UHID,
      UnderDr,
      SpecialNote,
      NurseSignM,
      NurseSignE,
      NurseSignN,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      Zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged    as Zlastchanged,
      _fluidentry : redirected to composition child zfluid_c_entry

}
