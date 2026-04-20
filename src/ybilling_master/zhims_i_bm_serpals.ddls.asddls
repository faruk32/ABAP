@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for ZBM_SERPALS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_BM_SERPALS
  as select from zbm_serp_alias
  composition [*] of ZHIMS_I_BM_SERPALS_ITEM as _child
{
  key payer           as Payer,
      rate            as Rate,
      serpack         as Serpack,
      spalias         as Spalias,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _child
}
