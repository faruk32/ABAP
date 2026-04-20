@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Basic View Consultation Visit Details'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED

define root view entity ZHIMS_C_IPD_CONS_VISIT_DTLHD
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_CONS_VISIT_DETLHD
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
      zdob,
      @EndUserText: {
        label: '',
        quickInfo: 'Age'
      }
      zage,
      @EndUserText: {
        label: '',
        quickInfo: 'Age Unit'
      }
      zage_unit,
      @EndUserText: {
        label: '',
        quickInfo: 'Blood Group'
      }
      zblood_grp,
      @EndUserText: {
        label: 'Gender',
        quickInfo: 'Gender'
      }
      zgender,
      full_name,
      @EndUserText: {
        label: 'Admission Date',
        quickInfo: 'Admission Date'
      }
      adm_date,
      @EndUserText: {
        label: 'Admission Time',
        quickInfo: 'Admission Time'
      }
      adm_time,
      adm_under,
      adm_underid,
      docdept,
      adm_under2,
      adm_under2id,
      adm_under3,
      adm_under3id,
      adm_under4,
      adm_under4id,
      adm_under5,
      adm_under5id,
      @EndUserText: {
        label: 'Allocation Bed',
        quickInfo: 'Allocation Bed'
      }
      alloc_bed,
      food,
      payeruhid,
      @Semantics.largeObject:{ mimeType: 'con_mimetype', fileName: 'con_filename',
      contentDispositionPreference: #INLINE }
      con_attachment,
      @Semantics.mimeType: true
      con_mimetype,
      con_filename,
      zlastchanged,
      zlcllastchanged,
      _condtl : redirected to composition child ZHIMS_C_IPD_CONS_VISIT_DTLITM

}
