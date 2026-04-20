@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Consultant Refer'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity ZCONSULTANT_C_REFER
  provider contract transactional_query
  as projection on ZCONSULTANT_I_REFER
{
  key Zuuid,
      @EndUserText.label: 'UHID No.'
      Uhid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Patient Code'
      @Search.defaultSearchElement: true
      InpNum,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      PatientName,
      Age,
      Sex,
      ConsultantName,
      Diagnosis,
      ReferDr,
      Department,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PURPOSE', element: 'value_low' },useForValidation: true}]
      Purpose,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_INTENSITY', element: 'value_low' },useForValidation: true}]
      ReferralIntensity,
      Reason,
      Signature,
      ReasonDate,
      ReasonTime,
      Findings,
      OtherFinding,
      remarks,
      ConsName,
      ConsDate,
      ConsTime,
      @UI.hidden: true 
      ConsSign,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_REFER_TYPE', element: 'text' },useForValidation: true}]
      @UI.hidden: true 
      Type,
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
