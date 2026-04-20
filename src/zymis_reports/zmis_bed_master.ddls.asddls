@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BED MASTER'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_BED_MASTER
  as select from ZHIMS_I_ZBED_MASTER_DTLD
{
  key Bedid                                  as Bedid,
  key BedType                                as BedType,
      @Consumption.valueHelpDefinition: [
          { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
  key Location                               as Location,
      Floor                                  as Floor,
      concat_with_space(Floor, Location, 1 ) as floorlocation,
      WardNo                                 as WardNo,
      WardDesc                               as WardDesc

}
