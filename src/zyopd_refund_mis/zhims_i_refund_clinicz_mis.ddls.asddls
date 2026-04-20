@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Clinic Booking'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_REFUND_CLINICZ_MIS as select from zclinic_book
association to parent ZHIMS_I_REFUND_HDR_MIS as _parent on  
                                                     $projection.payer = _parent.payer
                                               and      $projection.opd_id = _parent.opd_bill
{
//    key patient_id,
    key opd_id,
    key slno,
    key payer,
    payeruhid,
    so,
    soitem,
    patient_id,
    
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
    fromtime,
    totime,
    tele_book_id,
    cuky_field,
    @Semantics.amount.currencyCode: 'cuky_field'
    amount,
    @Semantics.amount.currencyCode: 'cuky_field'
    charge,
   
    disc,
    @Semantics.amount.currencyCode: 'cuky_field'
    doctor_pymt,
    @Semantics.amount.currencyCode: 'cuky_field'
    sum(doctor_pymt) as doctornetfees,
    remarks,
    refundstatus,
    _parent
    
}group by slno,
 opd_id, 
    payer,
    payeruhid,
    so,
    soitem,
    patient_id,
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
    fromtime,
    totime,
    tele_book_id,
    cuky_field,
    amount,
    charge, 
    disc,
    remarks,
    refundstatus,
    doctor_pymt

