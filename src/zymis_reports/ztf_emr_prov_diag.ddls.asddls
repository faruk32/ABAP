@EndUserText.label: 'TF for EMR Provisional Diagnosis'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_EMR_PROV_DIAG
  //with parameters parameter_name : parameter_type
returns
{
  client      : abap.clnt;
  patientId   : zpatient_id;
  admno       : zadm_id;
  admdate     : zdate;
  prodiag     : zchif_comp1000;
  nextadmdate : zdate;
  emrno       : zemr_no;
  emrdate     : zdate;

}
implemented by method
  ZCL_TF_EMR_PROV_DIAG=>get_data;