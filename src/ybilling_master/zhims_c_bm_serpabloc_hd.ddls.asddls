@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Service package blocked hd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_BM_SERPABLOC_HD 
 provider contract transactional_query
  as projection on ZHIMS_I_BM_SERPABLOC_HD
{
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'MaterialDescription' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key Serpack,
    Matno,
    Blocid,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged,
    _child : redirected to composition child ZHIMS_C_BM_SERPABLOC_Itm
}
