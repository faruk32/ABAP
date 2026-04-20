@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_SCHRAST_SD'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBM_SCHRAST_SD as select from zbm_schrast_sd
 association to parent ZHIMS_I_ZBM_SCHRAST as _header on  $projection.Payercat = _header.Payercat
                                                           and $projection.Schemerttyp = _header.Schemerttyp
{
    key schemerttyp as Schemerttyp,
    key payercat as Payercat,
   
    key itemno as Itemno,
    payer as Payer,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    lowlimit as Lowlimit,
    @Semantics.amount.currencyCode: 'CukyField'
    upperlimit as Upperlimit,
    points as Points,
    @Semantics.amount.currencyCode: 'CukyField'
    amount as Amount,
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
