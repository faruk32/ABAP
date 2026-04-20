@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS For OPD BILL Clinic Booking'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity ZMIS_OPD_BILL_CLINICBOOKING
  as select from ZHIMS_I_OPD_BILL
  association [1] to ZHIMS_I_PATIENT_REG as _pat on $projection.patient_id = _pat.customerid
{
  key opd_bill,
  key payer,
  key payeruhid,
  key patient_id,
  key _child.slno,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BOOKING_CATE', element: 'Bookcate' }}]
      @Consumption.filter: {  multipleSelections: true }
      _child.book_cat     as booking_cat,
      case _child.clinic_type
      when 'GENERAL' then 'General Clinic'
      when 'SUNDAY' then 'Sunday Clinic'
      when 'SPECIAL' then 'Special Clinic'
      when 'TELE' then 'Tele Medicine'
      when 'PAED' then 'Paed Nephro Uro Clinic'
      else 'Special Clinic'
      end                 as clinic_type,
      payername,
      pat_name,
      either,
      ( case when _child.docname is initial and _child.clinic_type = 'PAED'
                     then 'Paed Nephro Uro Clinic'
                   else _child.docname
             end
              )           as DoctorName,
      _child.spec         as DOC_DEPT,

      _child.refundstatus as refundstatus,
      _child.cancel_rsn   as cancel_rsn,
      _child.disc         as disc,
      vdate,
      zdate,
      ztime,
      cuky_field,
      rcpt_flag,
      srdiscount,
      _child.remarks      as remarks,
      @Semantics.amount.currencyCode: 'cuky_field'
      _child.doctor_pymt  as Doctorfees,
      @Semantics.amount.currencyCode: 'cuky_field'
      gross_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      discount,
      @Semantics.amount.currencyCode: 'cuky_field'
      cancel_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      net_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      refund_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      due_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      rcpt_amount,
      _pat.zmob           as patmobile,
      /* Associations */
      _child
//      _pat


}
where
  either = 'CL BOOKING'
