@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZIPD_ADM_ROLE'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_I_IPD_POBILLADM_PKG_ROLE
  as select from zipd_adm_role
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
  key itemno,
      hosdoc,
      doctorid,
      rolepl,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      fees,
      cancel_rsn,
      remarks,
      cancel,
      candt,
      cancelby,
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _hdr,
      _root
}
