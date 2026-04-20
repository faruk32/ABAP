@EndUserText.label: 'Table Function for Bed Status API'
@ClientHandling.type: #CLIENT_DEPENDENT
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
define table function ZTF_BED_STATUS_API
  //with parameters p_data : parameter_type
returns
{
  key client    : abap.clnt;
  key bedid     : zbed_id;
      bedtype   : zbed_type;
      location  : zlocation;
      floor     : zfloor;
      wardno    : zward_no;
      status    : zavl;
      patientid : zpatient_id;
      reg_id    : zpatient_id;
      name      : abap.char(100);
      age       : zage;
      gender    : zgender;
      under_doc : abap.char(50);

}
implemented by method
  zcl_bed_status=>get_data;