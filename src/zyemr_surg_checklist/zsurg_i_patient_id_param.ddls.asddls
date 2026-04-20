//@EndUserText.label: 'Patient ID Input'
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
//define view entity ZSURG_I_PATIENT_ID_PARAM
//as select from zpatient_reg
//{
//  @UI.identification: [
//    { position: 10, label: 'Patient ID' }
//  ]
//  cast( '' as abap.char(10) ) as zpatient_id
//}

@Metadata.allowExtensions: true
@EndUserText.label: 'Patient ID Input'
define abstract entity ZSURG_I_PATIENT_ID_PARAM
{
  @UI.identification: [
    { position: 10, label: 'Patient ID' }
  ]
  zpatient_id : abap.char(10);
}





