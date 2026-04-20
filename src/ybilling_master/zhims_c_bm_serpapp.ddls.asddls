@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for ZSER_PACK_APP'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_BM_SERPAPP provider contract transactional_query 
as projection on ZHIMS_I_BM_SERPAPP
{
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'Material' },
    additionalBinding: [{ localElement: 'Sername', element: 'MaterialDescription' , usage: #RESULT }]}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE} 
    key Serpack,
    Sername,
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' }}]   
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE} 
    Payer,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAYERCAT', element: 'value_low'},
      distinctValues: true
      }]
    Paycat,
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_RATE', element: 'Rate' }}]   
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE} 
    Rate,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'zvh_approved', element: 'value_low'},
      distinctValues: true
      }]
    Approved,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged
}
