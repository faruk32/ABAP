@EndUserText.label: 'Abstract entity Upload excel'
@Metadata.allowExtensions: true
define abstract entity ZEXCEL_UPLOAD_ABSTRACT
{
  mimeType    : abap.string(0);
  fileName    : abap.string(0);
  fileContent : abap.rawstring(0);
  process     : abap.char(1);
}
