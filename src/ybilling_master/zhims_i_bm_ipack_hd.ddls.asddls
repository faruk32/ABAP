@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for ZBM_IPACK- header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_BM_IPACK_HD as select from zbm_ipack_hd
composition [*] of ZHIMS_I_BM_IPACK_ITEM1 as _child1
composition [*] of ZHIMS_I_BM_IPACK_ITEM2 as _child2
composition [*] of ZHIMS_I_BM_IPACK_ITEM3 as _child3
composition [*] of ZHIMS_I_BM_IPACK_ITEM4 as _child4
{
    key ipdpack as Ipdpack,
    bedty as Bedty,
    noday as Noday,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    packamt as Packamt,
    vfrom as Vfrom,
    vto as Vto,
    @Semantics.user.createdBy: true
    zcreatedby as Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    zcreatedat as Zcreatedat,
    @Semantics.user.lastChangedBy: true
    zchngdby as Zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zlcllastchanged as Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged as Zlastchanged,
    _child1,
    _child2,
    _child3,
    _child4
}
