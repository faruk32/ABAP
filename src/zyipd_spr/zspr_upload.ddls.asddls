@EndUserText.label: 'SPR | Service Type Mass Upload Program'
define abstract entity ZSPR_UPLOAD
  //  with parameters parameter_name : parameter_type
{
//  key Id     : abap.char(1);        //Dummy Key. NOT IN USE
  
  @Semantics.largeObject: {
    mimeType : 'MimeType',
    fileName : 'FileName',
    contentDispositionPreference: #INLINE
  }
  Attachment : abap.rawstring(0);

  @Semantics.mimeType: true
  MimeType   : abap.char(100);

  @EndUserText.label: 'Filename'
  FileName   : abap.char(100);
}
