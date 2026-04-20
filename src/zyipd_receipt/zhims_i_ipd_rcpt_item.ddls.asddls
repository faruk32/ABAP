@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD Receipt Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_RCPT_ITEM
  as select from zipd_rcpt_item
  association to parent ZHIMS_I_IPD_RCPT_HD as _parent on  $projection.Paymenttype = _parent.Paymenttype
                                                       and $projection.Receiptid   = _parent.Receiptid

{
  key paymenttype  as Paymenttype,
  key receiptid    as Receiptid,
  key slno         as Slno,
      patientid    as Patientid,
      finalpid     as Finalpid,
      advpatid     as Advpatid,
      admissionno  as Admissionno,
      bedno        as Bedno,
      paymentmode  as Paymentmode,
      @Semantics.amount.currencyCode : 'Cuky'
      ipdamount    as Ipdamount,
      marchantbank as Marchantbank,
      traceno      as Traceno,
      approvalcode as Approvalcode,
      ecsno        as Ecsno,
      chequeno     as Chequeno,
      documentsno  as Documentsno,
      ipddate      as Ipddate,
      bank         as Bank,
      cuky         as Cuky,
      llastchanged as Llastchanged,
      zlastchanged as Zlastchanged,
      _parent
}
