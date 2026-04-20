@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Service package block itm'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_BM_SERPABLOC_Itm
 as projection on ZHIMS_I_BM_SERPABLOC_Itm
{
    key Serpack,
    key Itemno,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAYERCAT', element: 'value_low'},
      distinctValues: true
      }]
    Paycat,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged,
    _parent: redirected to parent ZHIMS_C_BM_SERPABLOC_HD
}
