@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Medical Certificate 2'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZYMEDICAL_C_CRT
  provider contract transactional_query
  as projection on ZYMEDICAL_I_CRT
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @EndUserText.label: 'Patient Code'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
  key PatientCode,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      PatientName,
      Sex,
      Resident,
      Under,
      DateFrm,
      DateTo,
      Died,
      Time,
      CmpYear,
      AgeMnth,
      AgeDay,
      AgeHr,
      DueConsA,
      DueConsB,
      DueConsC,
      IntervalDth,
      UseOffice,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      DeathYesNo,
      VerifDate,
      Doctor,
      Date1,
      Time1,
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
