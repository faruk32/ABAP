@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Calculate Receipt Amount'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZCAL_REC_NET_AMT
  as select from ZHIMS_I_IPD_RCPT_HD
{
//  key   Paymenttype,
//  key   Receiptid,
//  key   Patientid,
//  key   Finalpid,
//  key   Advpatid,
  key   Admissionno,
        Cuky,
        @Semantics.amount.currencyCode:'Cuky'
        sum( Receiptamount ) as recamt
        /* Associations */
        //    _child
}
group by
//  Paymenttype,
//  Receiptid,
//  Patientid,
//  Finalpid,
//  Advpatid,
  Admissionno,
  Cuky
