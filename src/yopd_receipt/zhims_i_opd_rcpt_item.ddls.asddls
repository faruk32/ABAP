@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for OPD Receipt Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_RCPT_ITEM as select from zopd_rcpt_item
association to parent ZHIMS_I_OPD_RCPT_HD as _parent  on $projection.Receiptno = _parent.Receiptno
                                                      and $projection.Billno = _parent.Billno
    and $projection.patientid = _parent.patientid
{
    key receiptno as Receiptno,
    key patientid as patientid,
    key billno as Billno,
    key slno as Slno,
    paymentmode as Paymentmode,
    @Semantics.amount.currencyCode: 'cuky'
    opdamount as Opdamount,
    marchantbank as Marchantbank,
    traceno as Traceno,
    approvalcode as Approvalcode,
    ecsno as Ecsno,
    chequeno as Chequeno,
    documentsno as Documentsno,
    opddate as Opddate,
    bank as Bank,
    cuky as Cuky,
    @Semantics.systemDateTime.lastChangedAt: true
    llastchanged as Llastchanged,
    @Semantics.systemDateTime.createdAt: true
    zlastchanged as Zlastchanged,
    _parent
    
}
