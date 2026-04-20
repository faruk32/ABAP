@EndUserText.label: 'Patient Registration: Mass Upload'
@Metadata.allowExtensions: true

define abstract entity ZMU_PATIENT_REG_ABSTRACT
{
  mimeType    : abap.string(0);
  fileName    : abap.string(0);
  fileContent : abap.rawstring(0);
//  process     : abap.char(1);
}
