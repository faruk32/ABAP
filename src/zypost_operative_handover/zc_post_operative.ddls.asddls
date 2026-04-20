@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Post Operative'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_POST_OPERATIVE
  provider contract transactional_query
  as projection on ZI_POST_OPERATIVE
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
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFTTO', element: 'value_low' },useForValidation: true}]
      ShiftTo,
      EntryDate,
      EntryTime,
      SurgeryName,
      DrugsUsed,
      IvFluid,
      FluidInput,
      FluidOutput,
      BloodLoss,
      BloodTransfusion,
      IntraOperative,
      Temperature,
      Hr,
      Rr,
      Bp,
      Crt,
      Peripheries,
      Spo2,
      Inotropic,
      drains,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ETTUBE', element: 'value_low' },useForValidation: true}]
      EtTube,
      EttSize,
      EttLength,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      SurgeonNote,
      ArrivalTime,
      AnesthesiologistName,
      AnesthesiologistSign,
      DoctorName,
      DoctorSign,
      PostOpAdvice,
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
