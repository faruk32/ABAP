@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of service package rate item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_SERPART_ITEM 
as projection on ZHIMS_I_ZBM_SERPART_ITEM
{
    key Serpack,
    key Item,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_RATETY', element: 'Ratety' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Ratety,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Charge,
    @Semantics.amount.currencyCode: 'CukyField'
    Fees,
    Points,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_TIME_SLOT', element: 'text' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Tslot,
    Validfo,
    Validto,
    Zlcllastchanged,
    Zlastchanged,
    _parent: redirected to parent ZHIMS_C_ZBM_SERPART_HD
}
