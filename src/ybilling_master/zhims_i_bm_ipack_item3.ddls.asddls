@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for ZBM_IPACK- item3'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_BM_IPACK_ITEM3 as select from zbm_ipack_item3
association to parent ZHIMS_I_BM_IPACK_HD as _parent on $projection.Ipdpack = _parent.Ipdpack
{
    key ipdpack as Ipdpack,
    key itemno as Itemno,
    billshd as Billshd,
    sublimit as Sublimit,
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
    _parent
}
