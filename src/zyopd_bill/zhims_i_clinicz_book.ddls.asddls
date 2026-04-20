@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Clinic Booking'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zhims_i_clinicz_book
  as select from zclinic_book
  association to parent ZHIMS_I_OPD_BILL as _parent on  $projection.payer     = _parent.payer
                                                    and $projection.opd_id    = _parent.opd_bill
                                                    and $projection.payeruhid = _parent.payeruhid
  //  association [1] to ZHIMS_I_PATIENT_REG     as reg     on  $projection.patient_id = reg.customerid


{
      //    key patient_id,
  key opd_id,
  key slno,
  key payer,
  key payeruhid,
      docmatnr,
      so,
      soitem,
      patient_id,
      patlocation,
      //      _parent.location,
      booking_type,

      book_cat,
      book_date,
      week_days,
      spec,
      doctype,
      docname,
      doctorid,
      clinic_type,
      doctor_slot,

      tele_book_id,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      charge,

      disc,
      @Semantics.amount.currencyCode: 'cuky_field'
      doctor_pymt,
      remarks,
      cancel_rsn,
      refundstatus,
      refundedby,
      refunddate,
      refundtime,
      refundmode,
      refundrefno,
      cancelby,
      canceldate,
      canceltime,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      llastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _parent
      //      reg


}
