@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for OPD Receipt Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define root view entity ZHIMS_I_OPD_RCPT_HD as select from zopd_rcpt_hd 
composition [*] of ZHIMS_I_OPD_RCPT_ITEM as _child
{
    key receiptno as Receiptno,
    key patientid as patientid,
    key billno as Billno,
    paydate as Paydate,
    paytime as Paytime,
//    @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_OPD_BILL', element: 'opd_bill' }}]
     @Semantics.amount.currencyCode: 'cuky'
    billamount as Billamount,
    @Semantics.amount.currencyCode: 'cuky'
    dueamount as Dueamount,
    @Semantics.amount.currencyCode: 'cuky'
    receamount as Receamount,
    cuky as Cuky,
    reason as Reason,
    @Semantics.systemDateTime.lastChangedAt: true
    llastchanged as Llastchanged,
    @Semantics.systemDateTime.createdAt: true
    zlastchanged as Zlastchanged,
    _child
}
