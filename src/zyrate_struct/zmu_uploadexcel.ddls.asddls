@EndUserText.label: 'UPLOAD EXCEL'
define abstract entity ZMU_UPLOADEXCEL

{
  @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
  contentDispositionPreference: #INLINE }
  @UI.lineItem:[{position: 55, label: 'Pharmacy Print', importance: #HIGH}]
  @UI.fieldGroup: [{ position: 55, label: 'Pharmacy Print'}]
  @UI.identification: [{ position: 55 }]
  attachment : zattach;
  @UI.hidden : true
  @Semantics.mimeType: true
  mimetype   : zmtype;
  @UI.hidden : true
  filename   : zfile_name;

}
