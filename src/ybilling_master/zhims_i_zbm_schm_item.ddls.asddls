@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_SCHM_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBM_SCHM_ITEM as select from zbm_schm_item
 association to parent ZHIMS_I_ZBM_SCHM as _parent on $projection.Scheme = _parent.Scheme
                                                           
{
    key scheme as Scheme,
    key itemno as Itemno,
    ratetyp as Ratetyp,
    zcreatedby as Zcreatedby,
    zcreatedat as Zcreatedat,
    zchngdby as Zchngdby,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
    _parent
}
