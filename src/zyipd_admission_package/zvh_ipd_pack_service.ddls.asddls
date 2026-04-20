@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for IPD PACK SERV'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_IPD_PACK_SERVICE
  as select distinct from ZP_TF_IPD_PACK_SERVICE
{
      @UI.hidden: true
  key id,
      @UI.hidden: true
  key patientid,
      //      @UI.hidden: true
      //  key ipdbill,
      @UI.lineItem: [{ position: 10, label: 'Current Date' }]
      @EndUserText.label: 'Date'
  key cast ( currentdate as abap.dats) as Currentdate,
      @UI.hidden: true
  key matnr,
      //      @UI.hidden: true
  key admid,
      @UI.hidden: true
  key payercat,
      @UI.hidden: true
  key payeruhid,
      @UI.hidden: true
  key payername,
      //     admissiondate,
      @UI.lineItem: [{ position: 20, label: 'Service' }]
  key matdesc,
//      @UI.hidden: true
  key matgrp,
      @UI.lineItem: [{ position: 50, label: 'Bill Head' }]
  key billhead,
      @UI.lineItem: [{ position: 60, label: 'Sub Bill Head' }]
  key subbillhead,

      @UI.lineItem: [{ position: 30, label: 'Quantity' }]
      @EndUserText.label: 'Quantity'
   qty,
   @UI.hidden: true
   cukyfield,
   //      @Semantics.amount.currencyCode : 'cukyfield'
   //     rate,
   @UI.lineItem: [{ position: 40, label: 'Amount' }]
   @Semantics.amount.currencyCode : 'cukyfield'
   amount
}
where
      id          is not initial
  and currentdate is not initial
  and billhead    is not initial
