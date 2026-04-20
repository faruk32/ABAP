@EndUserText.label: 'Cancel Master'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_CANCEL_MASTER
  //with parameters parameter_name : parameter_type
returns
{
      client         : abap.clnt;
      cancel_date    : zdate;
      cancel_time    : ztime;
      bill_type      : abap.char( 20 );
      bill_no        : zadm_id;
      bill_date      : zdate;
      sub_bill       : zadm_id;
      bill_item      : zitm_no;
      item_desc      : maktx;
      item_matnr     : matnr;
      doctor_id      : matnr;
      doctor_name    : abap.char(80);
      patient_id     : abap.char( 10 );
      gross_bill_amt : zamount;
      cancel_amt     : zamount;
      cancel_remark  : zremark;
      CUKY           : abap.cuky;

}
implemented by method
  ZCL_TF_CANCEL_MASTER=>GET_DATA;