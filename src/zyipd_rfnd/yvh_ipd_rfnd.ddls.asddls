@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for IPD Refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ] } */
define view entity YVH_IPD_RFND
  as select distinct from ZHIMS_I_IPD_RCPT_HD
  association [1] to ZHIMS_I_IPD_DISWARD as _disward on
  //  $projection.Patientid   = _disward.Patientid
  $projection.Admissionno = _disward.Admissionid
{
      @UI.hidden: true
  key Paymenttype,
  key Receiptid,
      @UI.hidden: true
      Patientid,
      @UI.hidden: true
      Finalpid,
      @UI.hidden: true
      Advpatid,
      Admissionno,
      Patname,
      @Semantics.amount.currencyCode : 'Cuky'
      Receiptamount,
      @UI.hidden: true
      Billtype,
      @UI.hidden: true
      Cuky,
      @UI.hidden: true
      _disward.Diswardid,
      _disward
}
where
      Receiptid          is not initial
  and _disward.Diswardid is null
