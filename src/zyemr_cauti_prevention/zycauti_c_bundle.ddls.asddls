@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Cauti Bundle Prevention'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZYCAUTI_C_BUNDLE
  provider contract transactional_query
  as projection on ZYCAUTI_I_BUNDLE
{
      @UI.hidden: true
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @UI.selectionField: [{ position: 10 }]
  key PatientCode,
      PatientId,
      PatientName,
      Age,
      Sex,
      Consultant,
      Zdate,
      Ztime,
      DateCath,
      TimeCath,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_CATHETER', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      CathType,
      DateInsert,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG_SHIFT_TIME', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ShiftInsert,
      NoDays,
      CathIndicat,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Hand,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Article,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Urethral,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Catheter,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      AllowUrine,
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
      Zlastchanged,
      /* Associations */
      _Orders : redirected to composition child ZYCAUTI_C_ORDER
}
