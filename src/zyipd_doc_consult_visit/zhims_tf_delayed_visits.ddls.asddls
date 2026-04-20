@EndUserText.label: 'Delayed Visits (Gap > 36 Hours)'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZHIMS_TF_DELAYED_VISITS
  //  with parameters
  //    @Environment.systemField: #CLIENT
  //    p_client : abap.clnt
returns
{
  client        : abap.clnt;
  patient_id    : zpatient_id;
  adm_id        : zadm_id;
  slno          : zitem_no;
  full_name     : abap.char(120);
  docname       : zdoc_name;
  vdate         : zdate;
  vtime         : ztime;
  remarks       : zchar500;

  -- Info about the previous reference point (for validation)
  prev_ref_type : abap.char(30); -- 'ADMISSION' or 'PREV_VISIT'
  prev_date     : zdate;
  prev_time     : ztime;

  -- Calculated Delay
  delay_seconds : abap.int8;
  delay_display : abap.char(20); -- HH:MM format
}
implemented by method
  zcl_tf_delayed_visits=>get_delayed_visits;