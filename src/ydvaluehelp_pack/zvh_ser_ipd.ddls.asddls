@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for IPD Service Package'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_SER_IPD
//  as select from C_BOMMaterialVH
  as select from ZEXTC_BOMMaterialVH as c_bom
  //  //  *************************************************
    inner join   ZC_Userlocation     as uloc on uloc.user_cb              = $session.user
                                             and(
                                               (
                                                 uloc.Location            = c_bom.PlantLocation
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
  key c_bom.Material,
  key c_bom.PlantLocation,
      c_bom.MaterialDescription,
      c_bom.AuthorizationGroup,
      c_bom.Product,
      c_bom.ProductExternalID,
      c_bom.ProductType,
      c_bom.ProductGroup,
      @UI.hidden: true
      _deletation.IsMarkedForDeletion as deletflag,
      /* Associations */
//      _ProductGroup_2,
//      _ProductType,
      _deletation
}
where
   _deletation.IsMarkedForDeletion != 'X' and
     c_bom.ProductType = 'ZSER'
  or c_bom.ProductType = 'ZOT'
