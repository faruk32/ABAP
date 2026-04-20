@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for ZBM_SERPALS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_BM_SERPALS provider contract transactional_query 
as projection on ZHIMS_I_BM_SERPALS
{
    
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' }}]   
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
//    @UI.hidden: true
    @EndUserText.label: 'Payer'
    key Payer,
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_RATE', element: 'Rate' }}]   
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    @UI.hidden: true
    Rate,
    @UI.hidden: true
    Serpack,
    @UI.hidden: true
    Spalias,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged,
    _child : redirected to composition child ZHIMS_C_BM_SERPALS_ITEM
}
