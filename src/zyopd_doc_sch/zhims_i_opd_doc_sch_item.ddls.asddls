@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Doctor Scheduling Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_DOC_SCH_ITEM
  as select from zopd_doc_sche_i
  association to parent ZHIMS_I_OPD_DOC_SCH_HD as _parent on  $projection.Dept    = _parent.Dept
                                                          and $projection.Docname = _parent.Docname
                                                          and $projection.Location = _parent.Location
{ 
  key dept            as Dept,
  key docname         as Docname,
  key slno            as Slno,
  key selectday       as Selectday,
  key location        as Location,
      room            as Room,
      chamber         as Chamber,
      shift           as Shift,
      ftime           as Ftime,
      totime          as Totime,
      //      cast( ftime as abap.char(6) ) as casted_time,
      //      //    concat(
      //      //     concat(substring( ftime, 6, 2 ), ':'),
      //      //     concat(substring( ftime, 4, 2 ), concat(':', substring( ftime, 2, 2 )))
      //      //     ) as readFromTime,
      //      tstmp_current_utctimestamp()  as tstmp,
      ////      tstmp_to_tims( tstmp_current_utctimestamp(),
      ////                abap_system_timezone( $session.client,'NULL' ),
      ////                $session.client,
      ////                'NULL' )            as time_read,



      intervals       as Intervals,
      nopat           as Nopat,
      availability    as Availability,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchngdby        as Zchngdby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _parent
}
