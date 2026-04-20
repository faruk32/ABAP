@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for service package alias'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_BM_SERPALS_ITEM
  as select from zbm_serp_alias_i
  association to parent ZHIMS_I_BM_SERPALS as _parent on $projection.Payer = _parent.Payer
{
  key payer           as Payer,
  key item            as Item,
      matnr           as Matnr,
      rate            as Rate,
      serpack         as Serpack,
      spalias         as Spalias,
      consumables     as Consumables,
      validfo         as Validfo,
      validto         as Validto,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _parent
}
