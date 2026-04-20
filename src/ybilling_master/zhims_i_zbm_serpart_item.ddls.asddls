@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of service package rate item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBM_SERPART_ITEM as select from zbm_serpart_item
association to parent ZHIMS_I_ZBM_SERPART_HD as _parent on $projection.Serpack = _parent.Serpack
{
    key serpack as Serpack,
    key item as Item,
    ratety as Ratety,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    charge as Charge,
    @Semantics.amount.currencyCode: 'CukyField'
    fees as Fees,
    points as Points,
    tslot as Tslot,
    validfo as Validfo,
    validto as Validto,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
    _parent
}
