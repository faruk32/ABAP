@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD admission pat_id'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZVH_IPD_ADMPAT
  as select from ZVH_PATIENT_ADM_BILL
  association [1] to ZHIMS_I_IPD_DISCHARGE as _discharge on  $projection.customerid  = _discharge.Zpatientid
                                                         and $projection.AdmissionId = _discharge.Zadmissionid
{
      @UI.hidden: true
  key zpatient_id,
      @UI.hidden: true
  key AdmissionId,
      @EndUserText.label: 'UHID'
  key customerid,
      @UI.hidden: true
  key _discharge.Zdischargeid as dischargeid,
      @EndUserText.label: 'Patient Name'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      concatenated_name,
      @EndUserText.label: 'Mobile No'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      zmob,
      @UI.hidden: true

      /* Associations */
      _admission
}
where
  (
       AdmissionId             is null
    or _discharge.Zdischargeid is not initial
  )
  and  customerid              is not initial
