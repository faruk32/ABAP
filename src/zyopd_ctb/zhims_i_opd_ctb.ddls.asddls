@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Clinic Tele Booking'
define root view entity ZHIMS_I_OPD_CTB
  as select from zopd_ctb        as opdctb
  //  ****************************

    inner join   ZC_Userlocation as uloc on uloc.user_cb          = $session.user
                                         and(
                                           (
                                             uloc.Location        = opdctb.location
                                           )
                                           or

                                           (
                                             uloc.Location        = ''
                                             and(
                                               opdctb.location    = ''
                                               or opdctb.location = 'KOLKATA'
                                               or opdctb.location = 'SILIGURI'
                                             )
                                           )

                                           or

                                           (
                                             uloc.Location        = 'KOLKATA'
                                             and(
                                               opdctb.location    = ''
                                               or opdctb.location = 'KOLKATA'
                                             )
                                           )

                                         )

  //  ****************************
  composition [*] of ZHIMS_I_OPD_CTB_SLOTS as _child
  //association [*] to ZHIMS_I_OPD_DOC_SCH_ITEM as _DOCSCH on $projection.Zbookdate = _DOCSCH.Selectday
  //                                                           and $projection.docname = _DOCSCH.Docname


{

  key opdctb.doctorid        as Doctorid,
  key opdctb.zbookdate       as Zbookdate,
  key opdctb.location        as Location,
      opdctb.zcustid         as Zcustid,
      //    key ztelebookingid as Ztelebookingid,
      opdctb.zpatientid      as Zpatientid,
      opdctb.zfname          as Zfname,
      opdctb.zmname          as Zmname,
      opdctb.zlname          as Zlname,
      opdctb.docname,
      opdctb.booking_type,
      opdctb.book_cat,
      opdctb.week_days,
      opdctb.spec,
      opdctb.doctype,
      opdctb.fromtime,
      opdctb.totime,
      opdctb.tele_book_id,
      opdctb.zmob            as Zmob,
      opdctb.zpayer          as Zpayer,
      //   _DOCSCH.Availability as Availability,
      opdctb.zscheduletime   as Zscheduletime,
      opdctb.zclinictype     as Zclinictype,
      opdctb.zclinicschedule as Zclinicschedule,
      @Semantics.systemDateTime.lastChangedAt: true
      opdctb.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.createdAt:  true
      opdctb.zlastchanged    as Zlastchanged,
      //    _DOCSCH,
      _child
      //    _association_name // Make association public
}
