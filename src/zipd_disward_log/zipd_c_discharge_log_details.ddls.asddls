@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Discharge Ward Log'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZIPD_C_DISCHARGE_LOG_DETAILS
  provider contract transactional_query
  as projection on ZIPD_I_DISCHARGE_LOG_DETAILS
{
  key Logid,
  key Patientid,
  key Admissionid,
  key Diswardid,
      Dischargeid,
      Patientname,
      Zdate,
      Ztime,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zchangedby,
      Zchangeat,
      ChangingOperation,
      Zlcllastchanged,
      Zlastchanged
}
