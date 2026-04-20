@EndUserText.label: 'Table Function of Admission Package'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function YTF_ADM_PACKAGE
  //with parameters parameter_name : parameter_type
returns
{
  client    : abap.clnt;
  patientId : zpatient_id;
  admid     : zadm_id;
  packname  : abap.char(1000);
  @Semantics.amount.currencyCode : 'cuky'
  packRate  : zamount;
  cuky      : abap.cuky;
  
}
implemented by method
  ZCL_TF_ADM_PACK=>get_data;