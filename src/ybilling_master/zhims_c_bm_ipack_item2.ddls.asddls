@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for ZBM_IPACK- item2(Pack Detail)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_BM_IPACK_ITEM2 
as projection on ZHIMS_I_BM_IPACK_ITEM2
{
    key Ipdpack,
    key Itemno,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_ZBILL_HEAD_TY', element: 'Billhead' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Billhd,
    Limits,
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
    _parent: redirected to parent ZHIMS_C_BM_IPACK_HD
}
