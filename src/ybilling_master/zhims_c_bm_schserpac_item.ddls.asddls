@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of Scheme service package item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_BM_SCHSERPAC_ITEM 
as projection on ZHIMS_I_BM_SCHSERPAC_ITEM
{
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'MaterialDescription' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key Serpack,
    key Schrtty,
    key Item,
    Incr,
    Roundto,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'zvh_rounded_ty', element: 'value_low'},
      distinctValues: true
      }]
    Roundingty,
    Disc,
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
    _parent: redirected to parent ZHIMS_C_BM_SCHSERPAC_HD 
}
