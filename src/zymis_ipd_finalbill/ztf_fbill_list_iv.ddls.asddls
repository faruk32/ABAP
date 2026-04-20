@EndUserText.label: 'Table Fanction of Final Bill List4'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_FBILL_LIST_IV
  //with parameters parameter_name : parameter_type
returns
{
  client      : abap.clnt;
  patientId   : zpatient_id;
  admno       : zadm_id;
  fbillno     : zipd_bill;
  fbilldt     : zdate;
  patientname : abap.char( 120 );
  payer       : abap.char( 120 );
  payerCat    : zpayer;
  status      : abap.char( 20 );
  icu         : abap.numc( 4 );
  daycare     : abap.numc( 4 );
  icubcharge  : abap.numc( 4 );
  icuisorm    : abap.numc( 4 );
  isoicurm    : abap.numc( 4 );
  rgeneral    : abap.numc( 4 );
  rexec       : abap.numc( 4 );
  rdouble     : abap.numc( 4 );
  singel      : abap.numc( 4 );
  pvtisorm    : abap.numc( 4 );
  isoward     : abap.numc( 4 );
  icuward     : abap.numc( 4 );
  hduward     : abap.numc( 4 );
  generalward : abap.numc( 4 );
  angio1      : abap.numc( 4 );
  privateroom : abap.numc( 4 );
  semipriroom : abap.numc( 4 );
  gyne        : abap.numc( 4 );
  pediaICU    : abap.numc( 4 );
  paediaWard  : abap.numc( 4 );
  icuLv1      : abap.numc( 4 );
  icuLv3      : abap.numc( 4 );
  iciburn     : abap.numc( 4 );
  icuLv2      : abap.numc( 4 );
  neonatal    : abap.numc( 4 );
  suiteroom   : abap.numc( 4 );
  wardiso     : abap.numc( 4 );

}
implemented by method
  ZCL_TF_IPD_FBILL_LIST4=>get_data;