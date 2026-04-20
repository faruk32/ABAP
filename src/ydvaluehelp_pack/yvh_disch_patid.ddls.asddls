@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'After Discharge Patient Id'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_DISCH_PATID
  as select from ZHIMS_I_IPD_DISCHARGE as _discharge
  association [1] to zipd_fbill_hdr as _final on $projection.Zadmissionid = _final.adm_id
  association [1] to ZHIMS_I_IPD_DISWARD as _disward on  $projection.Zpatientid   = _disward.Patientid
                                                     and $projection.Zadmissionid = _disward.Admissionid
                                                     and $projection.Zdischargeid = _disward.Dischargeid
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Admission Id'
  key Zadmissionid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Patient Id'
  key Zpatientid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Discharge Id'
  key Zdischargeid,
      @UI.hidden: true
      _disward.Diswardid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Patient Name'
      Zpatientname,
      @EndUserText.label: 'Effective Date'
      Zeffectdt,
      @EndUserText.label: 'Effective Time'
      Zeffecttime,
      _final.status,
      _disward,
      _final
}
where
  _disward.Diswardid is null
  and _final.status = 'FINAL'
