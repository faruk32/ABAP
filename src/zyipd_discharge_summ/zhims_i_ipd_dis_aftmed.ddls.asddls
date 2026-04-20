@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZIPD_DIS_AFTMED'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_DIS_AFTMED
  as select from zipd_dis_aftmed
  association to parent ZHIMS_I_IPD_DISCH_SUMM as _summ5 on  $projection.patient_id   = _summ5.patient_id
                                                         and $projection.adm_id       = _summ5.adm_id
                                                         and $projection.discharge_id = _summ5.discharge_id
{
  key patient_id,
  key adm_id,
  key discharge_id,
  key itemno,
      zmatnr,
      zmaktx,
      drug,
      molecule,
      dose,
      route,
      freq_time,
      zdate,
      ztime,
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
      _summ5
}
