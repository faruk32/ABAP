@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Patient Booked of Doctor'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZDOC_I_PAT_BOOKED
  as select from zclinic_book
  association [1..1] to ZHIMS_I_DOC_SIGN as _doc on $projection.Doctorid = _doc.doctorid
{
  key opd_id       as OpdId,
  key payer        as Payer,
  key slno         as Slno,
  key payeruhid    as Payeruhid,
      docmatnr     as Docmatnr,
      //      so           as So,
      //      soitem       as Soitem,
      patient_id   as PatientId,
      patlocation  as Patlocation,
      booking_type as BookingType,
      book_cat     as BookCat,
      book_date    as BookDate,
      week_days    as WeekDays,
      spec         as Spec,
      doctype      as Doctype,
      docname      as Docname,
      doctorid     as Doctorid,
      clinic_type  as ClinicType,
      doctor_slot  as DoctorSlot,
      tele_book_id as TeleBookId,
      _doc
}
where
      _doc.doctoruserid = $session.user
  and book_date         = $session.system_date
  and cancelby          is initial
