@EndUserText.label: 'Table Function for ROL & ROQ'
@ClientHandling.type: #CLIENT_DEPENDENT
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
define table function ZTF_ROL_ROQ_MIS
  //  with parameters
  //    p_date_from : abap.dats,
  //    p_date_to   : abap.dats,
  //    p_dept      : abap.char( 3 )
returns
{
  key client        : abap.clnt;
  key material      : matnr;
      material_des  : maktx;
      material_type : abap.char( 20 );
      quan          : abap.unit( 3 );
      cuky          : abap.cuky;
      drugtype      : zdrugtype;
      leadtime      : zleadtime1;
      orderingcost  : zorderingcost1;
      quantity      : zquanty;
      tot_cost      : abap.curr( 10, 2 );
      unit_cost     : abap.curr( 10, 2 );
      daliy_avg     : zquanty;
      reorder_lvl   : zquanty;
      eoq           : zquanty;
      eoq_check     : zquanty;
      roq_check     : zquanty;
      roq           : zquanty;
      storage       : zstorage;

}
implemented by method
  zcl_rol_roq_mis=>get_data;