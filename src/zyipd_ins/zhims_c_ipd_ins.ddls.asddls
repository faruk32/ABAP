@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for IPD Insurance'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_IPD_INS as select from zipd_ins
{ 
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'customerid' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key patient_id,
    key ipd_id,
    cury_field,
    @Semantics.amount.currencyCode : 'cury_field'
    ins_limit,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_IPD_LIMITEXC', element: 'text'},
      distinctValues: true }]
    limit_exe,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_IPD_SANC', element: 'text'},
      distinctValues: true }]
    sanc,
    tpa_ref,
    remark
}
