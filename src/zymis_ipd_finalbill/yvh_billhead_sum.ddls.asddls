@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of the IPD bill head'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_BILLHEAD_SUM
  as select from ZP_TF_IPD_PACK_SERVICE
{
  key admid,
      //    matdesc,
      //    matgrp,
      billhead,
      //    subbillhead,
      cukyfield,
      @Semantics.amount.currencyCode : 'cukyfield'
      sum( amount ) as billamt
}
group by
  admid,
  billhead,
  cukyfield
