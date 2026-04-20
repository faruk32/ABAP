@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD DOCTOR LEAVE'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zhims_i_opd_doc_leave
  as select from zdoc_sch_leave
  association to parent ZHIMS_I_OPD_DOC_SCH_HD as _parent on  $projection.Dept    = _parent.Dept
                                                          and $projection.Docname = _parent.Docname
                                                          and $projection.Location = _parent.Location
{
  key dept     as Dept,
  key docname  as Docname,
  key slno     as Slno,
  key location as Location,
      fromdt   as Fromdt,
      todt     as Todt,
      remarks  as Remarks,
      _parent
}
