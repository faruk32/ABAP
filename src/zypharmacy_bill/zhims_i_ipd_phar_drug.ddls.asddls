@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for IPD drug item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_PHAR_DRUG
  as select from zphr_drug_itm
  //   composition of target_data_source_name as _association_name
  association to parent ZHIMS_I_PHAR_BILL as _pharBill on  $projection.ZpatientId  = _pharBill.ZpatientId
                                                       and $projection.ZpharBillNo = _pharBill.ZpharBillNo
                                                       and $projection.AdmId       = _pharBill.AdmId
                                                       and $projection.Stlocation  = _pharBill.Stlocation
  //
{
  key    zpatient_id     as ZpatientId,
  key    zphar_bill_no   as ZpharBillNo,
  key    adm_id          as AdmId,
  key    itm_no          as ItmNo,
  key    stlocation      as Stlocation,
         matkl           as moleculedes,
         drug_batch      as DrugBatch,
         drug_des        as Drugdes,
         batch           as Batch,
         exp_dt          as ExpDt,
         cuky_field      as CukyField,
         quan_field      as QuanField,
         @Semantics.amount.currencyCode: 'CukyField'
         zrate           as Zrate,
         @Semantics.quantity.unitOfMeasure: 'QuanField'
         zqty            as Zqty,
         @Semantics.quantity.unitOfMeasure: 'QuanField'
         indent_qty      as Indent_qty,
         zdisc_per       as ZdiscPer,
         @Semantics.amount.currencyCode: 'CukyField'
         zdisc_amt       as ZdiscAmt,
         @Semantics.amount.currencyCode: 'CukyField'
         znet_amt        as ZnetAmt,
         cancel,
         cancel_rsn,
         remarks,
         candt           as Candt,
         cancelby        as Cancelby,
         canceltime,
         zsprflag,
         @Semantics.user.createdBy: true
         zcreatedby      as ZcreatedBy,
         @Semantics.systemDateTime.createdAt: true
         zcreatedat      as ZcreatedAt,
         @Semantics.user.lastChangedBy: true
         zchngdby        as ZchangedBy,
         //      @Semantics.user.lastChangedBy: true
         zchngdat        as ZchngdAt,
         @Semantics.systemDateTime.localInstanceLastChangedAt: true
         zlcllastchanged as Zlcllastchanged,
         @Semantics.systemDateTime.lastChangedAt: true
         zlastchanged    as Zlastchanged,
         _pharBill
}
