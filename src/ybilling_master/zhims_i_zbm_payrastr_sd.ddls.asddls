@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_PAYRASTR_SD'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBM_PAYRASTR_SD as select from zbm_payrastr_sd
association to parent ZHIMS_I_ZBM_PAYRASTR as _header on $projection.Payer = _header.Payer 
                                                        
{
    key payer as Payer,
    key itemno as Itemno,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    lowlimit as Lowlimit,
    @Semantics.amount.currencyCode: 'CukyField'
    upperlimit as Upperlimit,
    points as Points,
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
    _header
}
