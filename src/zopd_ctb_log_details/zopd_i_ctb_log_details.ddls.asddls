@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic  View for CTB Header Log Table'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZOPD_I_CTB_LOG_DETAILS
  as select from zopd_ctb_log
  composition [*] of ZOPD_I_CTB_SLOT_LOG_DETAILS as _child
{
  key logid              as Logid,
  key doctorid           as Doctorid,
  key zbookdate          as Zbookdate,
      zcustid            as Zcustid,
      zpatientid         as Zpatientid,
      zpatientname       as Zpatientname,
      zfname             as Zfname,
      zmname             as Zmname,
      zlname             as Zlname,
      docname            as Docname,
      booking_type       as BookingType,
      book_cat           as BookCat,
      week_days          as WeekDays,
      spec               as Spec,
      doctype            as Doctype,
      fromtime           as Fromtime,
      totime             as Totime,
      tele_book_id       as TeleBookId,
      zmob               as Zmob,
      zpayer             as Zpayer,
      zscheduletime      as Zscheduletime,
      zclinictype        as Zclinictype,
      zclinicschedule    as Zclinicschedule,
      zchangedby         as Zchangedby,
      zchangeat          as Zchangeat,
      changing_operation as ChangingOperation,
      zlcllastchanged    as Zlcllastchanged,
      zlastchanged       as Zlastchanged,
      _child
      //      _association_name // Make association public
}
