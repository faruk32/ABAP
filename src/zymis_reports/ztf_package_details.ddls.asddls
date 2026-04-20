@EndUserText.label: 'Package Details'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_PACKAGE_DETAILS
  //with parameters parameter_name : parameter_type
returns
{
  client     : abap.clnt;
  pack_matnr : matnr;
  pack_name  : abap.char(40);
  pack_type  : abap.char(3);
  pack_dept  : abap.char(40);
  pack_val   : abap.curr( 13, 2 );
  pack_dur   : abap.char(3);
  CUKY       : abap.cuky;

}
implemented by method
  zcl_tf_pack_detail=>get_data;