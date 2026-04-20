@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Doctor Leave'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zopd_i_doc_lev_log_details
  as select from zdoc_sch_lev_log
  association to parent zopd_I_doc_sch_log_details as _parent on  $projection.Dept    = _parent.Dept
                                                              and $projection.Docname = _parent.Docname
                                                              and $projection.Logid   = _parent.Logid
{
  key logid              as Logid,
  key dept               as Dept,
  key docname            as Docname,
  key slno               as Slno,
      fromdt             as Fromdt,
      todt               as Todt,
      remarks            as Remarks,
      zchangedby         as Zchangedby,
      zchangeat          as Zchangeat,
      changing_operation as ChangingOperation,
      _parent
}
