@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view Payer for OT Structure'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZC_PAYER_OT_ITEM
  as projection on ZI_PAYER_OT_ITEM
{
  key Payer,
  key Uhid,
  key Slno,
      Matnr,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_BEDTYPE', entity.element: 'MaterialDescription'}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Bratetype,
      Grade,
      @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
      @Consumption.filter.defaultValue: 'INR'
      Cukyfield,
      @Semantics.amount.currencyCode :'Cukyfield'
      Otcharge,
      @Semantics.amount.currencyCode :'Cukyfield'
      Surfees,
      @Semantics.amount.currencyCode :'Cukyfield'
      Surassfees,
      @Semantics.amount.currencyCode :'Cukyfield'
      Anaesthe,
      Zlcllastchanged,
      Zlastchanged,
      _parent : redirected to parent ZC_PAYER_RATE_HD
}
