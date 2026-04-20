@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for opd service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zvh_opd_service
  //  as select from C_BOMMaterialVH
  //  //  *************************************************
  //  location wise fiteration added on 13.10.2025
  //  //  *************************************************
  as select from ZEXTC_BOMMaterialVH as c_bom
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
{
  key c_bom.Material,
  key c_bom.Plant,
      c_bom.MaterialDescription,
      //    _payerrate.Payer as payer,
      //    _payerrate.uhid as uhid,
      //    _payerrate._child.Rate as Rate,
      @UI.hidden: true
      c_bom.AuthorizationGroup,
      @UI.hidden: true
      c_bom.Product,
      @UI.hidden: true
      c_bom.ProductExternalID,
      //    @UI.hidden: true
      c_bom.ProductType,
      //    @UI.hidden: true
      c_bom.ProductGroup
      //    /* Associations */
      //    _ProductGroup_2,
      //    _ProductType
      //_payerrate
}
where
  c_bom.ProductType = 'ZPAT'
