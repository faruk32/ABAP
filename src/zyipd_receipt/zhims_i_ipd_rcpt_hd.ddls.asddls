@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD Receipt Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_IPD_RCPT_HD
  as select from zipd_rcpt_hd        as _head
  //**************************************************************
  //Siliguri Rollout Changes on 23.10.2025
  //**************************************************************
    inner join   ZHIMS_I_PATIENT_REG as _pat on(
      _pat.customerid    = _head.patientid
      or _pat.customerid = _head.finalpid
      or _pat.customerid = _head.advpatid
    )
    inner join   ZC_Userlocation     as uloc on uloc.user_cb         = $session.user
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
  composition [*] of ZHIMS_I_IPD_RCPT_ITEM as _child
{
  key _head.paymenttype   as Paymenttype,
  key _head.receiptid     as Receiptid,
      _head.patientid     as Patientid,
      _head.finalpid      as Finalpid,
      _head.advpatid      as Advpatid,
      _head.admissionno   as Admissionno,
      _head.patname       as Patname,
      _head.bedno         as Bedno,
      _head.paydate       as Paydate,
      _head.paytime       as Paytime,
      @Semantics.amount.currencyCode : 'Cuky'
      _head.receiptamount as Receiptamount,
      @Semantics.amount.currencyCode : 'Cuky'
      _head.billamount    as Billamount,
      _head.rectype       as Rectype,
      _head.billtype      as Billtype,
      _head.cuky          as Cuky,
      _head.remarks       as Remarks,
      _head.attachment,
      _head.mimetype,
      _head.filename,
      @Semantics.user.createdBy: true
      _head.zcreatedby    as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      _head.zcreatedat    as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      _head.zchngdby      as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      _head.llastchanged  as Llastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      _head.zlastchanged  as Zlastchanged,
      _child
}
