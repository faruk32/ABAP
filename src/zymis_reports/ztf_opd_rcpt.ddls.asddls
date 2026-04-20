@EndUserText.label: 'OPD receipt with refund'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_OPD_RCPT
  //with parameters parameter_name : parameter_type
returns
{
  client          : abap.clnt;
  ZpatientId      : zpatient_id;
  patientname     : abap.char( 120 );
  billtype        : zeither;
  BillNo          : zadm_id;
  transactiondate : abap.char(8);
  billdate        : zdate;
  @Semantics.amount.currencyCode : 'cuky'
  BillAmt         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  CancelAmt         : zamount;
  Rcptno          : abap.char( 120 );
  rcptitm         : zitem_no;
  rcptDate        : zdate;
  rcptdatetime : abp_creation_tstmpl;
  @Semantics.amount.currencyCode : 'cuky'
  RCPTAmt         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  dueamt          : zamount;
  ZpaymntMode     : zpayment_mode;
  ZdocNo          : zdoc_no;
  ReceiptZchngdby : abp_creation_user;
  rfndno          : abap.char( 120 );
  rfnddate        : zdate;
  @Semantics.amount.currencyCode : 'cuky'
  refundamt       : zamount;
  cuky            : abap.cuky;
  RefundZchngdby  : abp_creation_user;

}
implemented by method
  ZCL_TF_OPD_RCPT=>get_data;