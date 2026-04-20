@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Admission PKG DT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POBILLADM_PKG_DT
  as select from zipd_adm_pack_dt
  association to ZHIMS_I_IPD_POBILL_HD_PACKAGE        as _ROOT on  $projection.patient_id = _ROOT.patient_id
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
      bill_head,
      first_day,
      last_day,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      limit,
      zlcllastchanged,
      zlastchanged,
      _HDR,
      _ROOT
}
