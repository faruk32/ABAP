@EndUserText.label: 'Patient Area'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_PATIENT_AREA
  //with parameters parameter_name : parameter_type
returns
{
  key client       : abap.clnt;
  key customerid   : zadm_id;
  key opd_ipd_id   : zadm_id;
  key payeruhid    : abap.char( 10 );
      BILL_DATE    : zdate;
      patient_type : abap.char( 3 );
      pin_code     : zpin_code;
      location     : abap.char( 8 );
}
implemented by method
  ZCL_TF_PAT_AREA=>get_data;