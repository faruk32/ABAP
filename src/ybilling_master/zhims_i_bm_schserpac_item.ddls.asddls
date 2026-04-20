@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of Scheme service package itm'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_BM_SCHSERPAC_ITEM as select from zbm_schserpac_i
association to parent ZHIMS_I_BM_SCHSERPAC_HD as _parent on $projection.Serpack = _parent.Serpack
and $projection.Schrtty = _parent.Schrtty
{
    key serpack as Serpack,
    key schrtty as Schrtty,
    key item as Item,
    incr as Incr,
    roundto as Roundto,
    roundingty as Roundingty,
    disc as Disc,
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
