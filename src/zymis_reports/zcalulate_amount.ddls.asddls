@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Total cal hdr amt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZCALULATE_AMOUNT
  as select from zpharmacy_bill
{
  key zpatient_id ,    
//  key zphar_bill_no,  
  key adm_id ,         
  key stlocation ,     
      zipd_patient_id, 
      cuky_field,      
//      zgross_amt,      
//      zdisc_amt,       
     @Semantics.amount.currencyCode:'cuky_field'
     sum( znet_amt) as Phamt
//     @Semantics.amount.currencyCode:'cuky_field'
//      znet_amt
           
} group by zpatient_id, adm_id, stlocation, zipd_patient_id, cuky_field
