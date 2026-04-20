@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for service package alias item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_BM_SERPALS_ITEM
  as projection on ZHIMS_I_BM_SERPALS_ITEM
{
      //    @Search.defaultSearchElement: true
      //    @Search.fuzzinessThreshold: 0.7
      //    @Search.ranking: #HIGH
      //    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' }}]
      //    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @UI.hidden: true
  key Payer,
      //    @UI.hidden: true
  key Item,
      @UI.hidden: true
      Rate,
      Matnr,
      //    @UI.hidden: true
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'MaterialDescription' },
      additionalBinding: [{ element: 'Material', localElement: 'Matnr' }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Serpack,
      Spalias,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'YVH_SERVICE_CONSUM', element: 'value_low'}, useForValidation: true,
        distinctValues: true
        }]
      Consumables,
      Validfo,
      Validto,
      @UI.hidden: true
      Zlcllastchanged,
      @UI.hidden: true
      Zlastchanged,
      _parent : redirected to parent ZHIMS_C_BM_SERPALS
}
