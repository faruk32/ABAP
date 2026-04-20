@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of the consumable amount'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSUM_CON_AMT
  as select from YVH_CONSUM_YES
{
//  key   patientid,
//  key   ipdbill,
        //    key itmno,
        //    key currentdate,
        //    key matnr,
  key   admid,
        CukyField,
        
        @Semantics.amount.currencyCode: 'cukyfield'
        round( sum( DisAmt ), 0) as discAmt,
        @Semantics.amount.currencyCode: 'cukyfield'
        round( sum( AdjAmt ), 0) as grossAmt
}
group by
//  patientid,
//  ipdbill,
  admid,
  CukyField
  
  
