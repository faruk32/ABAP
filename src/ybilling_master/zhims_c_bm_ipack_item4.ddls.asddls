@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for ZBM_IPACK- item4 (Service)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_BM_IPACK_ITEM4 
as projection on ZHIMS_I_BM_IPACK_ITEM4
{
    key Ipdpack,
    key Itemno,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'MaterialDescription' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Ipdser,
    UnitField,
    @Semantics.quantity.unitOfMeasure: 'UnitField'
    Squan,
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
