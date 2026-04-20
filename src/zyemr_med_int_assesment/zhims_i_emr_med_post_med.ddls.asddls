@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Emergency Post Medication'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_EMR_MED_POST_MED
  as select from zemr_med_po_medc
  association to parent ZHIMS_I_EMR_MED_INT_AST as _postmed on  $projection.patient_id = _postmed.patientid
                                                            and $projection.emrno      = _postmed.emrno
{
  key patient_id,
  key emrno,
  key itemno,
      zmatnr,
      zmaktx,
      drug,
      molecule,
      dose,
      route,
      freq_time,
      zdate,
      ztime,
      doctor_name,
      zlcllastchanged,
      zlastchanged,
      _postmed
}
