@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for OPD BILL'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_OPD_SERVICE_BILL
  //    as select from C_BOMMaterialVH as c_bom
  as select from ZEXTC_BOMMaterialVH as c_bom
  //  //  *************************************************

  //    left outer join ZI_OPD_PACKAGE_HD   as srv_pack on srv_pack.material = c_bom.Material

    inner join   ZC_Userlocation     as uloc on uloc.user_cb              = $session.user
                                             and(
                                               (
                                                 uloc.Location            = c_bom.PlantLocation
                                                 //                                                        and uloc.Location       = srv_pack.location
                                               )
                                               or(
                                                 uloc.Location            = ''
                                                 and(
                                                   c_bom.PlantLocation    = 'KOLKATA'
                                                   or c_bom.PlantLocation = 'SILIGURI'
                                                 )
                                               )
                                             )
  // *******************************************************************
  association [1] to I_Product as _deletation on $projection.Material = _deletation.Product
// association [*] to I_CostCenter as _cost on $projection.ProfitCenter = _cost.ProfitCenter
{
  key c_bom.Material,
  @UI.hidden: true
  key c_bom.PlantLocation             as PlantLocation,
      c_bom.MaterialDescription,
      //    _payerrate.Payer as payer,
      //    _payerrate.uhid as uhid,
      //    _payerrate._child.Rate as Rate,
      @UI.hidden: true
      c_bom.AuthorizationGroup,
      @UI.hidden: true
      c_bom.Product,
      c_bom.ProfitCenter,
      @UI.hidden: true
      c_bom.ProductExternalID,
      _deletation.IsMarkedForDeletion as deletflag,
      //    @UI.hidden: true
      c_bom.ProductType,
      //    @UI.hidden: true
      c_bom.ProductGroup,
     
      _deletation
      //      _plant,
      //      _srv_pack
      //    /* Associations */
      //    _ProductGroup_2,
      //    _ProductType
      //_payerrate
}
where
      c_bom.ProductType               =  'ZPAT'
  or  c_bom.ProductType               =  'ZSER'
  and _deletation.IsMarkedForDeletion != 'X'
