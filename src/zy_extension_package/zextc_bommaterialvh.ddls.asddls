@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds Extension C_BOMMaterialVH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEXTC_BOMMaterialVH
  as select from C_BOMMaterialVH as c_bom
  association [*] to I_ProductPlantBasic as _plant on $projection.Material = _plant.Product


{
  key   c_bom.Material,
  key   _plant.Plant,
  key   case _plant.Plant
       when 'KL01' then 'KOLKATA'
       when 'SL01' then 'SILIGURI'
       else ''
     end as PlantLocation,
        _plant.ProfitCenter,
//        _cost.CostCenter,
        c_bom.MaterialDescription,
        c_bom.AuthorizationGroup,
        c_bom.Product,
        c_bom.ProductExternalID,
        c_bom.ProductType,
        c_bom.ProductGroup,

        /* Associations */
        c_bom._ProductGroup_2,
        c_bom._ProductType,
        _plant
//        _cost



}
