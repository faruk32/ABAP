@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Prescription'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMIS_E_PRESCRIPTION
  as select from ZTF_E_PRESCRIPTION as E_prep
  association [0..*] to ZHIMS_PATIENT_DETAILS as pat_reg on pat_reg.customerid = E_prep.patientid
  association [0..*] to zclinic_book          as clinic  on clinic.opd_id = E_prep.opd_bill
{
  key patientid,
  key opd_bill,
  key zuuid,
  key department,
  key clinic.book_cat,
      patientname,
      opddate,
      opdtime,
      doctorname,
      payername,
      pat_reg.zmob,
      pat_reg,
      clinic
}
