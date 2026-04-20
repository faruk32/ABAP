@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection viewOPD DOCTOR LEAVE'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_OPD_DOC_LEAVE
  as projection on zhims_i_opd_doc_leave
{
  key Dept,
  key Docname,
  key Slno,
  key Location,
      Fromdt,
      Todt,
      Remarks,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_OPD_DOC_SCH_HD
}
