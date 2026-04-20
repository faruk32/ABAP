@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Doctor Scheduling Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zopd_i_doc_sch_i_log_details
  as select from zopddocsch_i_log
  association to parent zopd_i_doc_sch_log_details as _parent on  $projection.Dept    = _parent.Dept
                                                              and $projection.Docname = _parent.Docname
                                                              and $projection.Logid   = _parent.Logid
{
  key logid              as Logid,
  key dept               as Dept,
  key docname            as Docname,
  key slno               as Slno,
  key selectday          as Selectday,
      room               as Room,
      chamber            as Chamber,
      shift              as Shift,
      ftime              as Ftime,
      totime             as Totime,
      intervals          as Intervals,
      nopat              as Nopat,
      availability       as Availability,
      zcreatedby         as Zcreatedby,
      zcreatedat         as Zcreatedat,
      zchangedby         as Zchangedby,
      zchangeat          as Zchangeat,
      changing_operation as ChangingOperation,
      zchngdby           as Zchngdby,
      zlcllastchanged    as Zlcllastchanged,
      zlastchanged       as Zlastchanged,
      _parent 
}
