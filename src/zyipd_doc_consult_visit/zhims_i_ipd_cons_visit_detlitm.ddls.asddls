@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View  Consultation Visit item'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZHIMS_I_IPD_CONS_VISIT_DETLITM
  as select from zipd_doc_consult
  association to parent ZHIMS_I_IPD_CONS_VISIT_DETLHD as _adm on  $projection.patient_id = _adm.patient_id
                                                              and $projection.adm_id     = _adm.adm_id

{
  key patient_id,
  key adm_id,
  key slno,
      docreg,      
      docname,
      doctype,
      vdate,
      vtime,
      remarks,
     
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _adm
}
