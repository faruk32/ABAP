@EndUserText.label: 'test'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_PHAR_RCPT
  //  with parameters transactiondate : zdate
returns
{
  client           : abap.clnt;
  ZpatientId       : zpatient_id;
  patientname      : abap.char( 120 );
  customertype     : zcust_status;
  BillNo           : zadm_id;
  transactiondate  : abap.char(8);
  billdate         : zdate;
  @Semantics.amount.currencyCode : 'cuky'
  BillAmt          : zamount;
  Rcptno           : zadm_id;
  rcptitm          : zitem_no;
  rcptDate         : zdate;
  @Semantics.amount.currencyCode : 'cuky'
  RCPTAmt          : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  dueamt           : zamount;
  ZpaymntMode      : zpayment_mode;
  ZdocNo           : zdoc_no;
  ReceiptZchngdby   : abp_creation_user;
  receiptcreatedat : abp_creation_tstmpl;
  rfndno           : zadm_id;
  rfnddate         : zdate;
  @Semantics.amount.currencyCode : 'cuky'
  refundamt        : zamount;
  cuky             : abap.cuky;
  RefundZchngdby   : abp_creation_user;

}
implemented by method
  ZCL_TF_PHAR_RCPT=>get_data;