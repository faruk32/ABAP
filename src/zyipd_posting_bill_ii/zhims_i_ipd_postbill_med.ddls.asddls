@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZPHR_DRUG_ITM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_MED
  as select from zphr_drug_itm

  association to ZHIMS_I_IPD_POSTBILL_HD            as _ROOT on  $projection.zpatient_id = _ROOT.patient_id
                                                             and $projection.adm_id      = _ROOT.adm_id
  association to parent ZHIMS_I_IPD_POSTBILL_MED_HD as _HDR  on  $projection.zpatient_id   = _HDR.zpatient_id
                                                             and $projection.adm_id        = _HDR.adm_id
                                                             and $projection.zphar_bill_no = _HDR.zphar_bill_no
                                                             and $projection.stlocation    = _HDR.stlocation
{
  key    zpatient_id,
  key    zphar_bill_no,
  key    adm_id,
  key    itm_no,
  key    stlocation,
         matkl,
         drug_batch,
         drug_des,
         batch,
         exp_dt,
         cuky_field,
         quan_field,
         @Semantics.amount.currencyCode: 'Cuky_Field'
         zrate,
         @Semantics.quantity.unitOfMeasure: 'Quan_Field'
         zqty,
         zdisc_per,
         @Semantics.amount.currencyCode: 'Cuky_Field'
         zdisc_amt,
         @Semantics.amount.currencyCode: 'Cuky_Field'
         znet_amt,
         cancel_rsn,
         remarks,
         display,
         zadd,
         @Semantics.user.createdBy: true
         zcreatedby,
         @Semantics.systemDateTime.createdAt: true
         zcreatedat,
         @Semantics.user.lastChangedBy: true
         zchngdby,
         //      @Semantics.user.lastChangedBy: true
         zchngdat,
         @Semantics.systemDateTime.localInstanceLastChangedAt: true
         zlcllastchanged,
         @Semantics.systemDateTime.lastChangedAt: true
         zlastchanged,
         _HDR,
         _ROOT
}
