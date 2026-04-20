@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH post billing HEADER value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_IPD_POSTING_BILL_HD
  as select from ZHIMS_I_IPD_ADM
{
      @EndUserText.label: 'UHID'
  key patient_id,
  key adm_id,
      @EndUserText.label: 'Patient Name'
      full_name
}
