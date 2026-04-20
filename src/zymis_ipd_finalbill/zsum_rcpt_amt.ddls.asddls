@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Receipt Amt for fbill Part2(Split3)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSUM_RCPT_AMT
  as select from zipd_rcpt_hd
{

  key finalpid,
  key admissionno,
      billtype,
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      sum( receiptamount ) as rcptAmt

}
where billtype = 'PART2'  
group by
  finalpid,
  admissionno,
  billtype,
  cuky
