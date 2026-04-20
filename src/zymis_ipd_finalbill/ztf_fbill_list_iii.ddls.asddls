@EndUserText.label: 'Table Fanction of Final Bill List3'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_FBILL_LIST_III

returns
{
  client      : abap.clnt;
  patient_id  : zpatient_id;
  ipd_bill    : abap.char( 10 );
  adm_id      : zadm_id;
  patientname : abap.char( 120 );
  payer       : abap.char( 120 );
  payerCat    : zpayer;
  status      : abap.char( 20 );
  poststatus  : abap.char( 10 );
  @Semantics.amount.currencyCode : 'CukyField'
  GrossAmt    : zamount;
  @Semantics.amount.currencyCode : 'CukyField'
  DiscAmt     : zamount;
  @Semantics.amount.currencyCode : 'CukyField'
  NetAmt      : zamount;
  @Semantics.amount.currencyCode : 'CukyField'
  rcptAmt     : zamount;
  @Semantics.amount.currencyCode : 'CukyField'
  pharrfndamt : zamount;
  @Semantics.amount.currencyCode : 'CukyField'
  rfndamt     : zamount;
  @Semantics.amount.currencyCode : 'CukyField'
  DueAmt      : zamount;
  misconcheck : abap.char( 5 );
  CukyField   : abap.cuky;

}
implemented by method
  ZCL_TF_IPD_FBILL_LIST3=>get_data;