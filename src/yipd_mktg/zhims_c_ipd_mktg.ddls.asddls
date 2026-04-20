@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD Admission Marketing'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'patient_id' ]
@Search.searchable: true
define root view entity ZHIMS_C_IPD_MKTG
  as select from zipd_mktg
{
      @ObjectModel.text.element: [ 'patient_id' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
     @Consumption.valueHelpDefinition: [{ entity.name: 'ZHIMS_C_PATIENT_REG', entity.element: 'zpatient_id' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key patient_id,
  key mktg_id,
        @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_ADM_TY', element: 'text'},
      distinctValues: true
      }]
      adm_typ
}
