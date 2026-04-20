@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Referred Doctor'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_REF_DOC
  as select from zipd_ref_doc
  association to parent ZHIMS_I_IPD_DISCH_SUMM as _summ2 on  $projection.patient_id   = _summ2.patient_id
                                                         and $projection.adm_id       = _summ2.adm_id
                                                         and $projection.discharge_id = _summ2.discharge_id

{
  key patient_id,
  key adm_id,
  key discharge_id,
  key itemno,
      doc_ref_id,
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
      _summ2
}
