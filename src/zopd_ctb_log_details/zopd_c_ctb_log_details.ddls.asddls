@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View CTB Header Log Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZOPD_C_CTB_LOG_DETAILS
  provider contract transactional_query
  as projection on ZOPD_I_CTB_LOG_DETAILS
{
  key Logid,
  key Doctorid,
  key Zbookdate,
      Zcustid,
      Zpatientid,
      Zpatientname,
      Zfname,
      Zmname,
      Zlname,
      Docname,
      BookingType,
      BookCat,
      WeekDays,
      Spec,
      Doctype,
      Fromtime,
      Totime,
      TeleBookId,
      Zmob,
      Zpayer,
      Zscheduletime,
      Zclinictype,
      Zclinicschedule,
      Zchangedby,
      Zchangeat,
      ChangingOperation,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _child : redirected to composition child ZOPD_C_CTB_SLOT_LOG_DETAILS
}
