@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Death Summary'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZDEATH_C_SUMM
  provider contract transactional_query
  as projection on ZDEATH_I_SUMM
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
      Age,
      Sex,
      BedNum,
      Address,
      AdmittedOn,
      AdmittedAt,
      ExpiredOn,
      ExpiredAt,
      Consultant,
      RefDoctor,
      DeathCause,
      TerminalEvents,
      AdmissionCause,
      AdmissionCause1,
      Referral,
      Pulse,
      BloodPressure,
      Temperature,
      RespiratoryRate,
      Saturation,
      Gcs,
      Consciousness,
      Others,
      CaseBrief,
      CaseBrief1,
      HospCourse,
      HospCourse1,
      Remarks,
      MedOffSign,
      MedOffDate,
      MedOffTime,
      ConsultantOffSign,
      ConsultantDate,
      ConsultantTime,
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
