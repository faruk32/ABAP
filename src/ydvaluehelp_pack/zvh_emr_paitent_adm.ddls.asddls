@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for emergency paitent admission'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ] } */
define view entity ZVH_EMR_PAITENT_ADM 
  //  as select distinct from ZHIMS_I_IPD_ADM as _admission
  //  association [1] to ZHIMS_I_PATIENT_REG   as _head      on  $projection.patient_id = _head.customerid
  //  association [1] to ZHIMS_I_IPD_DISCHARGE as _discharge on  $projection.patient_id  = _discharge.Zpatientid
  //                                                         and $projection.AdmissionId = _discharge.Zadmissionid
  //  association [1] to ZHIMS_I_IPD_DISWARD   as _disward   on  $projection.patient_id  = _disward.Patientid
  //                                                         and $projection.AdmissionId = _disward.Admissionid
  as select distinct from zipd_adm as _admission
  //*********************************************************
  //Commented on 20.10.2025 Location lower case
  //  association [1] to zpatient_reg    as _head      on  $projection.patient_id = _head.customerid
  //Commented on 20.10.2025 Location lower case
  association [1] to ZHIMS_I_PATIENT_REG as _head      on  $projection.patient_id = _head.customerid
  // Added ZHIMS_I_PATIENT_REG on 20.10.2025
  association [1] to ZC_Userlocation     as _uloc      on  _uloc.user_cb = $session.user // Added on 20.10.2025 for Siliguri Rollout
  //*********************************************************
  association [1] to zipd_discharge      as _discharge on  $projection.patient_id  = _discharge.zpatientid
                                                       and $projection.AdmissionId = _discharge.zadmissionid
  association [1] to zipd_disward        as _disward   on  $projection.patient_id  = _disward.patientid
                                                       and $projection.AdmissionId = _disward.admissionid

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

      @UI.hidden: true
  key _discharge.zdischargeid as Dischargeid,

      @UI.hidden: true
  key _disward.diswardid      as Diswardid,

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
      _admission.full_name    as concatenated_name,
      //      _head.concatenated_name as concatenated_name,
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
      _discharge,
      _disward,
      _uloc // Added on 20.10.2025 for Siliguri Rollout

}
where
  (
           _disward.diswardid      is null
    and    _discharge.zdischargeid is null
    // Added on 20.10.2025 for Siliguri Rollout
    and(
      (
           _uloc.Location          = _head.zloc_detl
      )
      or   _uloc.Location          = ''
      and(
           _head.zloc_detl         = 'KOLKATA'
        or _head.zloc_detl         = 'SILIGURI'
      )
    )
    // Added on 20.10.2025 for Siliguri Rollout
  )
