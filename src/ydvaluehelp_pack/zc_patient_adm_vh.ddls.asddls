@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Patient Admission valu help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZC_PATIENT_ADM_VH as select from ZVH_PATIENT_ADM_BILL
{
@UI.hidden: true
    key zpatient_id,
    customerid,
    concatenated_name,
    AdmissionId
//    @UI.hidden: true
//    DischargeId


} 
