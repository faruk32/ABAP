@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of Scheme service package hd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_BM_SCHSERPAC_HD 
provider contract transactional_query
  as projection on ZHIMS_I_BM_SCHSERPAC_HD
{
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'MaterialDescription' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key Serpack,
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_SCHEME_RTTYP', element: 'Schemerttyp' }}]   
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE} 
    key Schrtty,
     @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAYERCAT', element: 'value_low'},
      distinctValues: true
      }]
    Paycat,
     @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7                                                                         
    @Search.ranking: #HIGH                                                                                  
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' }}]   
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE} 
    Payer,
    Fromdt,
    Todt,
    @Semantics.user.createdBy: true
    Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    Zcreatedat,
    @Semantics.user.lastChangedBy: true
    Zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged,
    _child : redirected to composition child ZHIMS_C_BM_SCHSERPAC_ITEM
}
