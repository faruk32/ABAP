@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for OPD e-prescription'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
//@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZYVH_OPD_DOCTOR
//    as select from C_BOMMaterialVH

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
  association [1] to I_Product as _deletation on $projection.Material = _deletation.Product
{
      @UI.hidden: true
  key c_bom.Material,
      @Search.fuzzinessThreshold: 0.7
      @Search.defaultSearchElement: true
      @Search.ranking: #HIGH
      c_bom.MaterialDescription,
      @UI.hidden: true
      c_bom.AuthorizationGroup,
      @UI.hidden: true
      c_bom.Product,
      @UI.hidden: true
      c_bom.ProductExternalID,
      @UI.hidden: true
      _deletation.IsMarkedForDeletion as deletflag,
      @UI.hidden: true
      c_bom.ProductType,
      @UI.hidden: true
      c_bom.ProductGroup,
      _deletation
}
where
      c_bom.ProductType                     =  'ZPAT'
  or  c_bom.ProductType                     =  'ZSER'
  and _deletation.IsMarkedForDeletion != 'X'
