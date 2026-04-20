@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Anaesthesia Consent'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZCANAES_CONS
  provider contract transactional_query
  as projection on zianaes_cons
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
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      InterService,
      Name,
      AdmUnder,
      AuthDoc,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      GeneralAnaethesia,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Spinal,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      NerveBlock,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Intravenous,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Withsedation,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Withoutsedation,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa1,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa2,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa3,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa4,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa5,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa6,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa1e,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa2e,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa3e,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa4e,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Asa5e,
      PatRisk,
      HighRisk,
      PossibleComplications,
      ProcNotes,
      ActionPoints,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      IdentityNotRevealed,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Observers,
      PatientName2,
      PatSign,
      PatDate,
      PatTime,
      SubDecision,
      SubRelation,
      SubReason,
      SubSign,
      SubDate,
      SubTime,
      WitnessDecision     as WitnessName,
      WitnessRelation,
      WitnessSign,
      WitnessDate,
      WitnessTime,
      InterpreterDecision as InterpreterName,
      InterpreterTranslation,
      InterpreterSign,
      InterpreterDate,
      InterpreterTime,
      DocName,
      DocSign,
      DocReg,
      DocDate,
      DocTime,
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
