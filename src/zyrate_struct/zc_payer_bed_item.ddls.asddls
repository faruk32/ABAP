@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payer bed item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZC_PAYER_BED_ITEM
  as projection on ZI_PAYER_BED_ITEM
{
  key    Payer,
  key    Uhid,
  key    Bedid,
  key    Slno,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_USR_LOCATION', element: 'value_low' },useForValidation: true}]
         @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
         location,
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_BEDTYPE', entity.element: 'MaterialDescription'}]
         @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
         Bedtype,
         Ratetype,
         @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
         @Consumption.filter.defaultValue: 'INR'
         Cukyfield,

         @Semantics.amount.currencyCode: 'Cukyfield'
         Rate,
         Disc,
         @EndUserText.label: 'Valid From'
         validfo,
         @EndUserText.label: 'Valid To'
         validto,
         /* Associations */
         _parent : redirected to parent ZC_PAYER_RATE_HD
}
