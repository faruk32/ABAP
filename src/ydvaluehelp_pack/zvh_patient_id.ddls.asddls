@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Fetch receipt patient id'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ] } */
define view entity ZVH_PATIENT_ID
  as select distinct from ZHIMS_I_ZIPD_FBILL_HDR as _head
  //**************************************************************
  //Siliguri Rollout Changes on 23.10.2025
  //**************************************************************
    inner join            ZHIMS_I_PATIENT_REG    as _pat on _pat.customerid = _head.PatientId
    inner join            ZC_Userlocation        as uloc on uloc.user_cb         = $session.user
                                                         and(
                                                           (
                                                             uloc.Location       = _pat.zloc_detl
                                                           )
                                                           or(
                                                             uloc.Location       = ''
                                                             and(
                                                               _pat.zloc_detl    = 'KOLKATA'
                                                               or _pat.zloc_detl = 'SILIGURI'
                                                             )
                                                           )
                                                         )
  //**************************************************************
  association [1] to ZHIMS_I_PATIENT_REG   as _reg     on  $projection.PatientId = _reg.customerid
  association [1] to ZHIMS_I_IPD_DISCHARGE as _disch   on  $projection.PatientId   = _disch.Zpatientid
                                                       and $projection.AdmissionId = _disch.Zadmissionid
  association [1] to ZHIMS_I_IPD_DISWARD   as _disward on  $projection.PatientId   = _disward.Patientid
                                                       and $projection.AdmissionId = _disward.Admissionid

{
      @EndUserText.label: 'UHID'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _head.PatientId        as PatientId,
      @UI.hidden: true
  key _head.IpdBill,
      @UI.hidden: true
  key _disch.Zdischargeid    as Dischargeid,
      @UI.hidden: true
  key _disward.Diswardid,
      _reg.concatenated_name as Name,
      @EndUserText.label: 'Admission Id'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _head.AdmId            as AdmissionId,
      _head.Status,
      _reg,
      _disch,
      _disward
}
where
      _head.PatientId    is not initial
  and _head.AdmId        is not initial
  and _disward.Diswardid is null
  and _head.Status       = 'FINAL'
