@EndUserText.label: 'Virtual Table function for Time Buckets'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZVT_TIME_BUCKETS
returns
{
  client   : abap.clnt;
  low_sec  : abap.int8;
  high_sec : abap.int8;
  label    : abap.char(20);

}
implemented by method
  zcl_tf_time_buckets=>get_data;