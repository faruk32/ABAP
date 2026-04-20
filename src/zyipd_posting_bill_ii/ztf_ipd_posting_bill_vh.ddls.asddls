@EndUserText.label: 'Table Function For posting bill_2'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_IPD_POSTING_BILL_VH
  //with parameters parameter_name : parameter_type
returns
{
  client        : abap.clnt;
  admid         : zadm_id;
  patientid     : zpatient_id;
  subbillno     : abap.char( 20 );
  subbillitemno : zitem_no;
  subbilltype   : abap.char( 4 );
  mat_des       : maktx;
  matnr         : matnr;
  zdate         : zdate;

}
implemented by method
  zcl_posting_bill_vh=>fetch_data;