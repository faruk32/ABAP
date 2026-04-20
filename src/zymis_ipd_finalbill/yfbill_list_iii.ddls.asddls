@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Create MIS fbill list3'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YFBILL_LIST_III
  as select from ZTF_FBILL_LIST_III
{
  key patient_id,
  key ipd_bill,
  key adm_id,
      patientname,
      payer,
      payerCat,
      status,
      poststatus,
      case when poststatus is not initial
              then 'POST'
              else ''
              end   as post,
      @Semantics.amount.currencyCode : 'CukyField'
      GrossAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      DiscAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      NetAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      rcptAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      pharrfndamt,
      @Semantics.amount.currencyCode : 'CukyField'
      rfndamt,
      @Semantics.amount.currencyCode : 'CukyField'
      DueAmt,
      misconcheck,
      case when misconcheck is not initial
                then 'Bill Generated'
                else 'Bill Not Generated'
                end as checkbill,
      CukyField
}
