@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Discharge Ward Log'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZIPD_I_DISCHARGE_LOG_DETAILS
  as select from zipd_disward_log
  //composition of target_data_source_name as _association_name
{
  key logid              as Logid,
  key patientid          as Patientid,
  key admissionid        as Admissionid,
  key diswardid          as Diswardid,
      dischargeid        as Dischargeid,
      patientname        as Patientname,
      zdate              as Zdate,
      ztime              as Ztime,
      zcreatedby         as Zcreatedby,
      zcreatedat         as Zcreatedat,
      zchngdby           as Zchngdby,
      zchangedby         as Zchangedby,
      zchangeat          as Zchangeat,
      changing_operation as ChangingOperation,
      zlcllastchanged    as Zlcllastchanged,
      zlastchanged       as Zlastchanged
//      _association_name // Make association public
}
