@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Under Admission'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_i_IPD_UND_DOC
  as select from zadm_und_doc
  association to parent ZHIMS_I_IPD_DISCH_SUMM as _summ on  $projection.adm_id       = _summ.adm_id
                                                        and $projection.discharge_id = _summ.discharge_id
                                                        and $projection.patient_id   = _summ.patient_id
{
  key patient_id,
  key adm_id,
  key discharge_id,
  key itemno,
      doc_id,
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
      _summ
}
