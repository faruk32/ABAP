@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'custom entity I_MaterialPlant'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZEXT_I_MaterialPlant as select from I_ProductPlantBasic
{
   key Product,
   key Plant
   
}
