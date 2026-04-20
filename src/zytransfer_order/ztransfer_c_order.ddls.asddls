@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Transfer Order'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZTRANSFER_C_ORDER
  provider contract transactional_query
  as projection on ZTRANSFER_I_ORDER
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
      FromDr,
      FromBed,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCTOR_NAMES', element: 'Doctor' },useForValidation: true}]
      ToDr,
      ToBed,
      ProvDiagnosis,
      CurrentStatus,
      ShiftingReason,
      FurtherPan,
      Medication,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCTOR_NAMES', element: 'Doctor' },useForValidation: true}]
      FromSignature,
      FromTimestamp,
      FromRegistration,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCTOR_NAMES', element: 'Doctor' },useForValidation: true}]
      ToSignature,
      zdate,
      ztime,
      ToRegistration,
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
