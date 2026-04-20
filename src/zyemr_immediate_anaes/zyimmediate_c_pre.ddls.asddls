@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Immediate Anaesthetic'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZYIMMEDIATE_C_PRE
  provider contract transactional_query
  as projection on ZYIMMEDIATE_I_PRE
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
      @EndUserText.label: 'Admission Id'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @UI.selectionField: [{ position: 10 }]
  key AdmId,
      PatientId,
      PatientName,
      Age,
      Sex,
      Consultant,
      AdmDate,
      Medical,
      Vital,
      Bp,
      Hr,
      Room,
      Tem,
      Height,
      Weight,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ASA_PHYSICAL', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Asa,
      Allergy,
      PreMedi,
      Effect,
      Invest,
      Anaesthetic,
      Name,
      Sig,
      Date1,
      Time1,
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
