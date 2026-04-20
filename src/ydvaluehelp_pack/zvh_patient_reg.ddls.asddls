@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Patient Registration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
///*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ] } */
define view entity ZVH_PATIENT_REG
  as select distinct from ZHIMS_I_PATIENT_REG
  //  association [1] to ZHIMS_I_IPD_DISWARD as _disward on $projection.customerid = _disward.Patientid
{
       @UI.hidden: true
  key  zpatient_id,
       //      @UI.hidden: true
       //  key _disward.Diswardid,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Customer Id'
  key  customerid,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Name'
       zfname,
       zmname,
       zlname,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Name'
       concatenated_name,
       @UI.hidden: true
       zreligion,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Date of Birth'
       zdob,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Age'
       zage,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Age Unit'
       zage_unit,
       @UI.hidden: true
       zblood_grp,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Gender'
       zgender,
       @UI.hidden: true
       zstr_adr,
       @UI.hidden: true
       zlocality,
       @UI.hidden: true
       zcity,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Address'
       concatenated_add,
       @UI.hidden: true
       zpin_code,
       @UI.hidden: true
       zps,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @EndUserText.label: 'Mobile No.'
       zmob
       //      _disward
}
//where
//      customerid         is not initial
//  and _disward.Diswardid is null
