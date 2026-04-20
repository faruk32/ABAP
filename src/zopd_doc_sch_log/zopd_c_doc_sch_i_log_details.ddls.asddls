@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Doctor Sch Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity zopd_c_doc_sch_i_log_details
  as projection on zopd_i_doc_sch_i_log_details
  //  composition of target_data_source_name as _association_name
{
  key Logid,
  key Dept,
  key Docname,
  key Slno,
  key Selectday,
      Room,
      Chamber,
      Shift,
      Ftime,
      Totime,
      Intervals,
      Nopat,
      Availability,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zchangeat,
      ChangingOperation,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _parent  : redirected to parent zopd_c_doc_sch_log_details
      //      _association_name // Make association public
}
