@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Addmission Registration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ] } */
define view entity ZVH_ADM_REG
  as select from ZHIMS_I_PATIENT_REG as _head
  association [1] to ZHIMS_I_IPD_DISCHARGE as _discharge on $projection.customerid = _discharge.Zpatientid
  association [1] to ZHIMS_I_IPD_DISWARD   as _disward   on $projection.customerid = _disward.Patientid
  association [1] to ZHIMS_I_IPD_ADM       as _adm       on $projection.customerid = _adm.patient_id
  //
{
      @UI.hidden: true
  key _head.zpatient_id,
      @UI.hidden: true
  key _discharge.Zdischargeid as Dischargeid,
      @UI.hidden: true
  key _disward.Diswardid      as Diswardid,
      @UI.hidden: true
      @EndUserText.label: 'Admission Id'
  key _adm.adm_id             as AdmissionId,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Customer Id'
      _head.customerid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Name'
      _head.zfname,
      _head.zmname,
      _head.zlname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Name'
      concatenated_name,
      @UI.hidden: true
      _head.zreligion,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Date of Birth'
      _head.zdob,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Age'
      _head.zage,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Age Unit'
      _head.zage_unit,
      //      @UI.hidden: true
      _head.zblood_grp,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Gender'
      _head.zgender,
      @UI.hidden: true
      _head.zstr_adr,
      @UI.hidden: true
      _head.zlocality,
      @UI.hidden: true
      _head.zcity,
      //      @Search.defaultSearchElement: true
      //      @Search.fuzzinessThreshold: 0.7
      //      @Search.ranking: #HIGH
      //      @EndUserText.label: 'Address'
      //      concatenated_add,
      @UI.hidden: true
      _head.zpin_code,
      @UI.hidden: true
      _head.zps,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Mobile No.'
      _head.zmob,
      _discharge,
      _disward,
      _adm
}
//where     // Commented by Rajib for testing purpose on 04-02-2025
//  (
//        _discharge.Zdischargeid is null
//    and _disward.Diswardid      is null
//    and _adm.adm_id             is null
//  )
//  or(
//        _discharge.Zdischargeid is not null
//    and _disward.Diswardid      is not null
//    and _adm.adm_id             is not null
//  )
