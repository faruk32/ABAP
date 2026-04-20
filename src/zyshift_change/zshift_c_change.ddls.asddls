@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Shift Change'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZSHIFT_C_CHANGE
  provider contract transactional_query
  as projection on ZSHIFT_I_CHANGE
{
      @UI.hidden: true
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Patientid,
      Patientname,
      Age,
      Weight,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Gender,
      Consultant,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_SHIFT_TIME', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Shift,
      Diagnosis,
      PComplaints,
      CComplaints,
      Medical,
      FallScore,
      DvtScore,
      BradenScore,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Restraint,
      RSpecify,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Infection,
      ISpecify,
      Precaution,
      ShiftDate,
      ShiftTime,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      VitalSign,
      PainScore,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Reassessment,
      Gcs,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Allergy,
      ASpecify,
      Diet,
      CDiet,
      Abnormal,
      AbnormnalAction,
      NewSigns,
      SignAction,
      Blood,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      IvLine,
      LabInvest,
      LabPending,
      Radiology,
      RadioPending,
      Intake,
      Lunch,
      Dinner,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      IvDrips,
      IvDrops,
      Infusion,
      Urine,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Stools,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Emesis,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Drains,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Ostomy,
      Goals,
      Referral,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Procedures,
      Investigation,
      RadioInvest,
      Discharge,
      DischargePlanned,
      Other,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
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
