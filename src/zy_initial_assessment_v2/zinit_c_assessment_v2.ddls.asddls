@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Initial Assessment'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZINIT_C_ASSESSMENT_v2
  provider contract transactional_query
  as projection on ZINIT_I_ASSESSMENT_v2
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
      @EndUserText.label: 'Admission Id'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @UI.selectionField: [{ position: 10 }]
  key PatientCode,
      PatientId,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @UI.selectionField: [{ position: 20 }]
      PatientName,
      Age,
      Sex,
      @Consumption.valueHelpDefinition: [{ entity : { name: 'ZVH_DOCNAMES_INIT' , element: 'Doctor' },useForValidation: true }]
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
      PRUnit,
      Temperature,
      TempUnit,
      RespiratoryRate,
      RRUnit,
      BloodPressure,
      BPUnit,
      OtherRelevantFinding,
      Spo2,
      SPUnit,
      Cbc,
      CBCUnit,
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
//     @Semantics.timeZone: true
      DateTime1,
      date1,
      time1,
      SignPatient,
      NamePatient,
//      @Semantics.timeZone: true
      DateTime2,
      date2,
      time2,
      SignConsultant,
      NameConsultant,
      RegNumberConsultant,
      Date3,
      Time3,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'Filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged
}
