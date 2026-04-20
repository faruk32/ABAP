@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Basic View Consultation Visit item'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity ZHIMS_C_IPD_CONS_VISIT_DTLITM
  as projection on ZHIMS_I_IPD_CONS_VISIT_DETLITM

{
      @EndUserText: {
        label: 'Patient Id',
        quickInfo: 'Patient Id'
      }
  key patient_id,
      @EndUserText: {
        label: 'Admission Id',
        quickInfo: 'Admission Id'
      }
  key adm_id,
      @EndUserText: {
        label: 'Item No',
        quickInfo: 'Item No'
      }
  key slno,
      docreg,
      docname,
      doctype,
      vdate,
      vtime,
      remarks,
    
      @EndUserText: {
        label: 'Created By',
        quickInfo: 'Created By User'
      }
      @Semantics: {
        user.createdBy: true
      }
      zcreatedby,
      @EndUserText: {
        label: 'Created On',
        quickInfo: 'Creation Date Time'
      }
      @Semantics: {
        systemDateTime.createdAt: true
      }
      zcreatedat,
      @EndUserText: {
        label: 'Changed By',
        quickInfo: 'Local Instance Last Changed By User'
      }
      @Semantics: {
        user.lastChangedBy: true
      }
      zchangedby,
      @EndUserText: {
        label: 'Changed On',
        quickInfo: 'Local Instance Last Change Date Time'
      }
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      zlcllastchanged,
      @EndUserText: {
        label: 'Changed On',
        quickInfo: 'Last Change Date Time'
      }
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      zlastchanged,
      _adm : redirected to parent ZHIMS_C_IPD_CONS_VISIT_DTLHD
}
