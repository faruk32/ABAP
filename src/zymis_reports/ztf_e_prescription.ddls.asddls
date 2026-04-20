@EndUserText.label: 'Table Function of E Prescription'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_E_PRESCRIPTION
  //with parameters parameter_name : parameter_type
returns
{
  key client      : abap.clnt;
  key patientid   : zpatient_id;
  key opd_bill    : zadm_id;
  key zuuid       : uuid;
      patientname : zpatient_name;
      opddate     : zdate;
      opdtime     : abap.char(20);
      doctorname  : zdoctorname;
      payername   : abap.char(100);
      department  : abap.char( 50 );

}
implemented by method
  ZCL_TF_PRESCRIPTION=>GET_DATA;