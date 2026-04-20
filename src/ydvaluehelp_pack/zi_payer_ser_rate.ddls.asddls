@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for payer wise service rate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZI_PAYER_SER_RATE as select from zpayer_ser_rate
{
    key matcode as Matcode,
    matdesc as Matdesc,
    matgrp as Matgrp,
    form as Form,
    @Semantics.amount.currencyCode: 'cuky'
    zcghs as Zcghs,
    @Semantics.amount.currencyCode: 'cuky'
    zwbsh as Zwbsh,
    @Semantics.amount.currencyCode: 'cuky'
    zadbirla as Zadbirla,
    @Semantics.amount.currencyCode: 'cuky'
    zhdfc as Zhdfc,
    @Semantics.amount.currencyCode: 'cuky'
    zstheins as Zstheins,
    @Semantics.amount.currencyCode: 'cuky'
    zself as Zself,
    cuky as Cuky
}
