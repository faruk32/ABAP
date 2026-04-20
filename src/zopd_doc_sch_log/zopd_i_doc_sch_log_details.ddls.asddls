@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Doctor Scheduling Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity zopd_i_doc_sch_log_details
  as select from zopd_doc_sch_log
  composition [*] of zopd_i_doc_sch_i_log_details as _child
  composition [*] of zopd_i_doc_lev_log_details   as _leave

{
  key logid              as Logid,
  key dept               as Dept,
  key docname            as Docname,
      docid              as Docid,
      zcreatedby         as Zcreatedby,
      zcreatedat         as Zcreatedat,
      zchngdby           as Zchngdby,
      zchangedby         as Zchangedby,
      zchangeat          as Zchangeat,
      changing_operation as ChangingOperation,
      zlcllastchanged    as Zlcllastchanged,
      zlastchanged       as Zlastchanged,
      _child,
      _leave
      //    _association_name // Make association public
}
