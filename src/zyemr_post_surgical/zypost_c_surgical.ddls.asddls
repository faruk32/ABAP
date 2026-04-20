@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Post Surgical'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZYPOST_C_SURGICAL
  provider contract transactional_query
  as projection on ZYPOST_I_SURGICAL
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
      //      @EndUserText.label: 'Admission Id'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @UI.selectionField: [{ position: 10 }]
  key PatientCode,
      PatientId,
      PatientName,
      Age,
      Sex,
      Consultant,
      PostOperative,
      Wound,
      SpecialPatient,
      Nutrition,
      WhenStart,
      SpecialRefer,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      YesNo,
      AnyOther,
      Surgeon,
      Zdate,
      Ztime,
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
