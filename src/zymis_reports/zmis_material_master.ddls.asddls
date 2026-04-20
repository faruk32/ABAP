@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MATERIAL MASTER'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_MATERIAL_MASTER
  as select from I_Product            as product
    inner join   ZEXT_I_MaterialPlant as plant on plant.Product = product.Product
    inner join   ZC_Userlocation      as uloc  on uloc.user_cb      = $session.user
                                               and(
                                                 (
                                                   uloc.Loc         = plant.Plant
                                                 )
                                                 or

                                                 (
                                                   uloc.Loc         = ''
                                                   and(

                                                     plant.Plant    = 'KL01'
                                                     or plant.Plant = 'SL01'
                                                   )
                                                 )
                                               )
  association [*] to ZI_FBILL_HEAD as _billhead on $projection.ProductGroup = _billhead.Mtart

{
  key product.Product,
  key plant.Plant,
      product._Text.ProductName                 as description,
      _billhead.Billhead                        as Department,
      _billhead.Subbillhead                     as Subdepartment,
      product.ProductExternalID,
      product.ProductType,
      product._ProductTypeName.MaterialTypeName as Type,
      product.ProductGroup,
      @Consumption.valueHelpDefinition: [
         { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
         ]
      case plant.Plant when 'KL01'
      then 'KOLKATA'
             when 'SL01'
             then 'SILIGURI'
            else '' end                         as Location,

      _billhead,
      product._Text,
      product._ProductTypeName,
      product._ProductGroupText
}
where
     product.ProductType = 'ZSER'
  or product.ProductType = 'ZOT'
  or product.ProductType = 'ZPAT'
  or product.ProductType = 'ZPHA'
  or product.ProductType = 'ZCON'
