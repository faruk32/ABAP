@EndUserText.label: 'Timestamp Gap'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_DIFF_TIMESTAMP_INDENT
  //with parameters parameter_name : parameter_type
returns
{

  key client      : abap.clnt;
  key patientid   : abap.char(10);
  key itemno      : zitem_no;
  key slno        : zitem_no;
  key billno      : zadm_id;
  key indno       : abap.char(10);
      Qty1        : abap.int8;
      molecule    : abap.char(130);
      drugdes     : maktx;
      billqty     : abap.int8;
      indcdate    : zdate;
      billcdate   : zdate;
      indctime    : ztime;
      billctime   : ztime;
      gap_seconds : abap.int8;
      gdays       : abap.int8;
      ghours      : abap.int8;
      gmin        : abap.int8;
      gsecond     : abap.int8;

}
implemented by method
  zcl_gap_timestamp=>get_data;