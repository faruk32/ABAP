@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Pharmacy Bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zvh_pharmacybill as select from ZHIMS_I_OPD_BILL
//inner  join ZVH_PHAR_MAT as _drug on $projection.customerid = _drug.
{
    
   key opd_bill,
   key patient_id,
   payer,
   tpa_cor,
   cuky_field


}
