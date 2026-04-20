@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Patient for discharge summary'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PAT_DISCH_SUMM
  as select distinct from ZHIMS_I_IPD_ADM as _admission
  association [1] to ZHIMS_I_PATIENT_REG   as _head      on  $projection.patient_id = _head.customerid
//  association [1] to ZHIMS_I_IPD_DISCHARGE as _discharge on  $projection.patient_id  = _discharge.Zpatientid
//                                                         and $projection.AdmissionId = _discharge.Zadmissionid
  association [1] to ZHIMS_I_IPD_DISWARD   as _disward   on  $projection.patient_id  = _disward.Patientid
                                                         and $projection.AdmissionId = _disward.Admissionid

{
      @UI.hidden: true
  key _admission.patient_id,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Admission Id'
  key _admission.adm_id       as AdmissionId,

      //      @UI.hidden: true
      //  key _head.zpatient_id       as zpatient_id,

//      @UI.hidden: true
//  key _discharge.Zdischargeid as Dischargeid,

      @UI.hidden: true
  key _disward.Diswardid      as Diswardid,

      @EndUserText.label: 'Allocated Bed'
      _admission.alloc_bed    as AllocBed,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'UHID'
      _head.customerid        as customerid,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Full Name'
      _head.concatenated_name as concatenated_name,
      //
      //      @EndUserText.label: 'Admission Id'
      //      _admission.adm_id       as AdmissionId,
      //
      //      @EndUserText.label: 'Allocated Bed'
      //      _admission.alloc_bed    as AllocBed,
      @UI.hidden: true
      _head.zfname,
      @UI.hidden: true
      _head.zmname,
      @UI.hidden: true
      _head.zlname,
      @UI.hidden: true
      _head.zage,
      @UI.hidden: true
      _head.zage_unit,
      @UI.hidden: true
      _head.zgender,

      _head,
//      _discharge,
      _disward

}
where
  (
        _disward.Diswardid      is null
//    and _discharge.Zdischargeid is null
  )
