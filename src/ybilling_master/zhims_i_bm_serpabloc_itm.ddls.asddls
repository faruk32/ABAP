@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for Service package block itm'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_BM_SERPABLOC_Itm as select from zbm_serpabloc_i
association to parent ZHIMS_I_BM_SERPABLOC_HD as _parent on $projection.Serpack = _parent.Serpack
{
    key serpack as Serpack,
    key itemno as Itemno,
    paycat as Paycat,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zlcllastchanged as Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged as Zlastchanged,
    _parent
}
