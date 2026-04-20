@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Emergency Pre Medication'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_EMR_MED_PRE_MED
  as select from zemr_med_pre_med
  association to parent ZHIMS_I_EMR_MED_INT_AST as _premed on $projection.patient_id = _premed.patientid
                                                     and  $projection.emrno = _premed.emrno
//                                                     and $projection.discharge_id = _summ5.discharge_id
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
      durn,
      last_dose_d,
      last_dose_t,
      on_add,
      ndose,
      zlcllastchanged,
      zlastchanged,
      _premed
}
