@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_SCHRAST_BHD'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBM_SCHRAST_BHD as select from zbm_schrast_bhd
 association to parent ZHIMS_I_ZBM_SCHRAST as _header on  $projection.Payercat = _header.Payercat
                                                           and $projection.Schemerttyp = _header.Schemerttyp

{
    key schemerttyp as Schemerttyp,
    key payercat as Payercat,
    
    key itemno as Itemno,
    payer as Payer,
    billhead as Billhead,
    dept as Dept,
    zincrement as Zincrement,
    incrounded as Incrounded,
    incroundedtyp as Incroundedtyp,
    disc as Disc,
    discrounded as Discrounded,
    discroundedtyp as Discroundedtyp,
    cuky_field as CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    sarvicechrg as Sarvicechrg,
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
