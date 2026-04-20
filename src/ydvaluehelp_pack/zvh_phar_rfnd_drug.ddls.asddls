@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for pharmacy Refund drugs'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PHAR_RFND_DRUG as select from ZHIMS_I_PHAR_drug_itm
{
@UI.hidden: true
    key ZpatientId,
    key ZpharBillNo,
    @UI.hidden: true
    key AdmId,
    key ItmNo,
    Stlocation,
    DrugBatch,
    Drugdes,
    Batch,
    ExpDt,
    @UI.hidden: true
    CukyField,
    @UI.hidden: true
    QuanField,
    @Semantics.amount.currencyCode: 'CukyField'
    
    Zrate,
    @Semantics.quantity.unitOfMeasure: 'QuanField'
    Zqty,
    ZdiscPer,
    @UI.hidden: true
     @Semantics.amount.currencyCode: 'CukyField'
    ZdiscAmt,
    @UI.hidden: true
     @Semantics.amount.currencyCode: 'CukyField'
    ZnetAmt,

    /* Associations */
    _pharBill
}
