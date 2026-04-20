@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Posting Bill Patient Id'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ] } */
define view entity ZVH_PATIENT_POST
  as select from ZHIMS_I_IPD_POSTINGBILL_HDR as _head
  association [1] to ZHIMS_I_IPD_DISCHARGE as _disch on $projection.PatientId = _disch.Zpatientid
  association [1] to ZHIMS_I_IPD_DISWARD as _disward on $projection.PatientId = _disward.Patientid
{
      @EndUserText.label: 'UHID'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _head.PatientId as PatientId,
      @UI.hidden: true
  key _head.IpdBill,
      @UI.hidden: true
  key _disch.Zdischargeid as Dischargeid,
      @UI.hidden: true
  key _disward.Diswardid,
      @EndUserText.label: 'Admission Id'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _head.AdmId         as AdmissionId,
      _disch,
      _disward
} where _disward.Diswardid is null
