@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Manage ICU'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_MNG_ICU
  as select from zipd_mng_icu
  association to parent ZHIMS_I_IPD_DISCH_SUMM as _summ3 on  $projection.patient_id   = _summ3.patient_id
                                                         and $projection.adm_id       = _summ3.adm_id
                                                         and $projection.discharge_id = _summ3.discharge_id
{
  key patient_id,
  key adm_id,
  key discharge_id,
  key itemno,
      doc_icu_id,
      doc_name,
      dspln,
      role_play,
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
      _summ3
}
