@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Refund Amt for fbill Part2(Split3)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSUM_RFND_AMT
  as select from zipd_rfnd
{
  key finalpid,
  key adm_id,
      billtype,
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      sum( amount ) as rfndAmt
}
where billtype = 'PART2'
group by
  finalpid,
  adm_id,
  billtype,
  cuky
  
