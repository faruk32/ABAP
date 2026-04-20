@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for IPD Estimate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'patient_id' ]
@Search.searchable: true
define root view entity ZHIMS_C_IPD_ESTM
  as select from zipd_estimate
{
      //      @ObjectModel.text.element: [ 'patient_id' ]
//@Search.defaultSearchElement: true
//@Search.fuzzinessThreshold: 0.7                                                                         
//@Search.ranking: #HIGH                                                                                  
//@Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'customerid' }}]   
//@Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key patient_id,
      //        @ObjectModel.text.element: [ 'ipd_id' ]
      //      @Search.defaultSearchElement: true
//      @Search.defaultSearchElement: true
//      @Search.fuzzinessThreshold: 0.7
//      @Search.ranking: #HIGH
//      @Consumption.valueHelpDefinition: [{ entity.name: 'ZHIMS_C_IPD_ADM', entity.element: 'adm_id' }]
//      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key ipd_id as IpdId,
      estm   as Estm,
      package_details,
      cuky_field,
      @Semantics.amount.currencyCode : 'cuky_field'
      package_amount
}
