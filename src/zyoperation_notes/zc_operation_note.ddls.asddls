@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Operation Note'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_OPERATION_NOTE
  provider contract transactional_query
  as projection on ZI_OPERATION_NOTE
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'AdmId' },useForValidation: true}]
      @EndUserText.label: 'Patient Code'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
  key AdmId,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      PatientName,
      Age,
      Sex,
      Consultant,
      Surgeon,
      AsstSurgeon,
      Anaesthetist,
      OtNurse,
      Technician,
      PreDiagnosis,
      SurgicalProcedure,
      IncisionTime,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SITE', element: 'value_low' },useForValidation: true}]
      Site,
      Weight,
      EntryDate,
      EndTime,
      PostDiagnosis,
      PeriComplications,
      OperationNotes,
      Findings,
      ProcedureNotes,
      SurgicalSpecimene,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Drain,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      SpecialLines,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Catheters,
      AmtBloodLoss,
      BloodTransfused,
      SurgeonName,
      SurgeonSign,
      SysDates,
      SysTime,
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
