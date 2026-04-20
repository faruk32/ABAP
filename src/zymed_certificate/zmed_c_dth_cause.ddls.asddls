@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Cert Cause of Death'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZMED_C_DTH_CAUSE
  provider contract transactional_query
  as projection on ZMED_I_DTH_CAUSE
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'AdmId' },useForValidation: true}]
      @EndUserText.label: 'Patient Code'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
  key AdmId,
      BedNum,
      AdmDate,
      AdmTime,
      EntryDate,
      EntryTime,
      Age,
      Sex,
      DeceasedName,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DTH_AGE', element: 'value_low' },useForValidation: true}]
      AgeDeath,
      ImmediateCause,
      ImmediateCauseIcd,
      AntecedentCause,
      AntecedentCauseIcd,
      SignificantCondition,
      SignificantConditionIcd,
      StatisticalOfficerUse,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DTH_MANNER', element: 'value_low' },useForValidation: true}]
      MannerOfDeath,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YES_NO', element: 'value_low' },useForValidation: true}]
      InjuryOccur,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YES_NO', element: 'value_low' },useForValidation: true}]
      FemalePregnanat,
      DateOfVerification,
      SignatureMo,
      NameBlockLetter,
      RegistrationNum,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      PatientName,
      PatientRelName,
      Religion,
      Address,
      ExpiryDate,
      ExpiryTims,
      DeathCause,
      EntryDate2,
      SignatureMo2,
      NameBlockLetter2,
      RegistrationNum2,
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
