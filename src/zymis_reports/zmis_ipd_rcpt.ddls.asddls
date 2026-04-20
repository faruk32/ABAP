@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS for IPD Receipt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
@Metadata.allowExtensions: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ] } */
define root view entity ZMIS_IPD_RCPT
  as select from ZHIMS_I_IPD_RCPT_HD
  //  association [*] to ZHIMS_I_IPD_RCPT_ITEM as _item      on  $projection.Receiptid   = _item.Receiptid
  //                                                         and $projection.Paymenttype = _item.Paymenttype
  association [*] to ZHIMS_I_ZIPD_RFND   as _rfnd      on $projection.Receiptid = _rfnd.Billno
  association [*] to ZHIMS_I_IPD_ADM     as _adm       on $projection.Admissionno = _adm.adm_id
  association [1] to I_BusinessUserBasic as _createdby on $projection.Zcreatedby = _createdby.UserID
  //  association [1] to I_BusinessUserBasic   as _changedby on  $projection.zchngdby = _changedby.UserID

{
  key Paymenttype               as Paymenttype,
  key Receiptid                 as Receiptid,
  key _child.Slno               as SlNo,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Patientid                 as Patientid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Finalpid                  as Finalpid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Advpatid                  as Advpatid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Admissionno               as Admissionno,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Patname                   as Patname,
      @Semantics.amount.currencyCode : 'cuky'
      Receiptamount,
      @Semantics.amount.currencyCode : 'icuky'
      _child.Ipdamount          as Recamt,
      _child.Paymentmode        as Paymode,
      _child.Documentsno        as Docno,
      _child.Cuky               as icuky,
      _adm.payeruhid            as Payer,
      _adm.payer                as Payercat,
      _adm.location             as location,
      Paydate                   as Paydate,
      @UI.hidden: true
      Paytime                   as Paytime,
      Remarks                   as Remarks,
      Cuky,
      @Semantics.amount.currencyCode : 'rcuky'
      _rfnd.Amount              as RfndAmt,
      _rfnd.Cuky                as rcuky,
      Zcreatedby,
      Zchngdby,
      _createdby.PersonFullName as Createdby,
      //      _changedby.PersonFullName as Chngdby,
      _child,
      _rfnd,
      _adm,
      _createdby
      //      _changedby
}
