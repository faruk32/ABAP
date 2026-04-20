@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for ZBM_IPACK- header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_BM_IPACK_HD provider contract transactional_query
as projection on ZHIMS_I_BM_IPACK_HD
{
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_SERPACK', element: 'serpack' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key Ipdpack,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BEDASSIGN', element: 'BedType' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Bedty,
    Noday,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Packamt,
    Vfrom,
    Vto,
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
    _child1 : redirected to composition child ZHIMS_C_BM_IPACK_ITEM1,
    _child2 : redirected to composition child ZHIMS_C_BM_IPACK_ITEM2,
    _child3 : redirected to composition child ZHIMS_C_BM_IPACK_ITEM3,
    _child4 : redirected to composition child ZHIMS_C_BM_IPACK_ITEM4
}
