@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Fetch EMR no'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_EMR_NO as select from ZTF_EMR_PROV_DIAG
{
    key patientId,
    key admno,
    admdate,
    nextadmdate,
    case when nextadmdate is null
    then  '20250101' 
    else nextadmdate
    end as beforeadmdt
}
