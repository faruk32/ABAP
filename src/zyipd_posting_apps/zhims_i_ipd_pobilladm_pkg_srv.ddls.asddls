@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD adm pkg srv'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POBILLADM_PKG_SRV
  as select from zipd_adm_pck_srv
  association to ZHIMS_I_IPD_POBILL_HD_PACKAGE  as _ROOT on  $projection.patient_id = _ROOT.patient_id
                                                         and $projection.adm_id     = _ROOT.adm_id

  association to parent ZHIMS_I_IPD_POBILLADM_PKG_HDR as _HDR  on  $projection.zuuid      = _HDR.zuuid
                                                         and $projection.patient_id = _HDR.patient_id
                                                         and $projection.admpack    = _HDR.admpack
                                                         and $projection.adm_id     = _HDR.adm_id
{
  key zuuid,
  key adm_id,
  key patient_id,
  key admpack,
  key item_no,
      matnr,
      service,
      matgrp,
      @Semantics.quantity.unitOfMeasure: 'quan'
      quanty,

      quan,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      limit,
      pkgdate,
      billhead,
      subbillhead,
      zlcllastchanged,
      zlastchanged,
      _HDR,
      _ROOT
}
