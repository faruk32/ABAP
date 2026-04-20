@EndUserText.label: 'Table Function for IPD PACK SERV'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZP_TF_IPD_PACK_SERVICE
returns
{
  client      : abap.clnt;
  id          : uuid;
  patientid   : zpatient_id;
  //  ipdbill       : zipd_bill;
  currentdate : abap.char(8);
  matnr       : matnr;
  admid       : zadm_id;
  //  admissiondate : abap.char(8);
  matdesc     : zmat_desc;
  matgrp      : zmat_code;
  billhead    : zbill_head;
  subbillhead : zbill_subhead;
  payercat    : zpayer;
  payeruhid   : zpatient_id;
  payername   : abap.char(250);
  qty         : abap.numc(6);
  cukyfield   : abap.cuky;
  @Semantics.amount.currencyCode : 'cukyfield'
  amount      : zamount;
  
}
implemented by method
  ZCL_TF_IPD_PACK_SERVICE=>get_data;