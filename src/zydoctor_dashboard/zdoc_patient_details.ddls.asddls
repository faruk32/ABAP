@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Patient Details for Doctor Dashboard'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZDOC_PATIENT_DETAILS
  as select from    ZDOC_I_PAT_CONSULTED  as _opdpat
    left outer join ZHIMS_PATIENT_DETAILS as _patient on _opdpat.PatientId = _patient.customerid
  association [1..1] to zclinic_book as _patdet on  _opdpat.OpdId     = _patdet.opd_id
                                                and _opdpat.PatientId = _patdet.patient_id

{
  key _opdpat.OpdId,
  key _opdpat.Doctorid,
      _opdpat.BookDate,
      _opdpat.PatientId,
//      _opdpat.status,
      _patient.concatenated_name,
      cast( _patient.zage as abap.int4 ) as Age,


      _patdet.book_cat,
      _patdet
}
