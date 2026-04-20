@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Doctor Sch Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zopd_c_doc_sch_log_details
  provider contract transactional_query
  as projection on zopd_i_doc_sch_log_details
  //  as select from zopd_I_doc_sch_log_details
  //  composition of target_data_source_name as _association_name
{
  key Logid,
  key Dept,
  key Docname,
      Docid,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zchangedby,
      Zchangeat,
      ChangingOperation,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _child : redirected to composition child zopd_c_doc_sch_i_log_details,
      _leave : redirected to composition child zopd_c_doc_lev_log_details
      //      _association_name // Make association public
}
