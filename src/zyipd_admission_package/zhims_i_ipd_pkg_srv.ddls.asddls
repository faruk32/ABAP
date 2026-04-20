@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD adm pkg srv'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_PKG_SRV
  as select from zipd_adm_pck_srv
  association to parent ZHIMS_I_IPD_ADM_PKG_HDR as _hdr on $projection.zuuid = _hdr.zuuid 
and  $projection.patient_id = _hdr.patient_id
                                                        and $projection.admpack    = _hdr.admpack
                                                        and $projection.adm_id     = _hdr.adm_id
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
      _hdr
}
