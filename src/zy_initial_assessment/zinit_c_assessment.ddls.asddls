@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Initial Assessment'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZINIT_C_ASSESSMENT
  provider contract transactional_query
  as projection on ZINIT_I_ASSESSMENT
{
  key Zuuid,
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
      ConsultantName,
      AdmissionDate,
      EntryDate,
      EntryTime,
      ChiefComplaints,
      HistPresentIllness,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAST_ILLNESS', element: 'text' },useForValidation: true}]
      HistPastIllnessOpt,
      HistPastIllness,
      FamilyHistory,
      PersonalHistory,
      GynecologyHistory,
      MedicationHistory,
      Allergy,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAIN_ASSESS', element: 'text' },useForValidation: true}]
      PainAssessment,
      PulseRate,
      Temperature,
      RespiratoryRate,
      BloodPressure,
      OtherRelevantFinding,
      Spo2,
      Cbc,
      GCS,
      CardiovascularSystem,
      RespiratorySystem,
      Abdomen,
      Cns,
      GenitourinarySystem,
      MusculoskeletalSystem,
      OtherSystemicExam,
      ProvisionalDiagnosis,
      InvestigationAdvised,
      MedicationAdvised,
      DietPlan,
      FurtherPlan,
      RehabilitationPlan,
      OutcomeExpectation,
      SignMo,
      NameMo,
      RegistrationNumber,
      DateTime1,
      SignPatient,
      NamePatient,
      DateTime2,
      SignConsultant,
      NameConsultant,
      RegNumberConsultant,
      DateTime3,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'Filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged
}
