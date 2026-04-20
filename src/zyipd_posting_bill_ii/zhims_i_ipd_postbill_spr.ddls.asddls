@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZIPD_SPR_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_SPR
  as select from zipd_spr_item
  association to ZHIMS_I_IPD_POSTBILL_HD            as _ROOT on  $projection.patientid = _ROOT.patient_id
                                                             and $projection.adm_id    = _ROOT.adm_id
  association to parent ZHIMS_I_IPD_POSTBILL_SPR_HD as _HDR  on  $projection.patientid = _HDR.patientid
                                                             and $projection.adm_id    = _HDR.adm_id
                                                             and $projection.sprno     = _HDR.sprno
                                                             and $projection.zdate     = _HDR.zdate
{
  key patientid,
  key adm_id,
  key sprno,
  key zdate,
  key slno,
      bedno,
      bedtyp,
      payer,
      payeruhid,
      payerdes,
      quan_field,
      matnr,
      sarvpackage,
      matgrp,
      form,
      @Semantics.quantity.unitOfMeasure: 'Quan_Field'
      zqty,
      cuky_field,
      @Semantics.amount.currencyCode: 'Cuky_Field'
      charge,
      @Semantics.amount.currencyCode: 'Cuky_Field'
      amt,
      cancle,
      cancel_rsn,
      calremarks,
      remark,
      boolean,
      apprv,
      display,
      zadd,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _HDR,
      _ROOT
}
