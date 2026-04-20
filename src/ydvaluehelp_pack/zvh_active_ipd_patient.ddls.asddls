@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help : IPD Active Patient'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zvh_active_IPD_patient
  as select from ZHIMS_I_IPD_ADM as _patient
  association [*] to ZHIMS_I_IPD_DISCHARGE as _discharge on  $projection.adm_id  != _discharge.Zadmissionid
                                                         and _discharge.Zdischargeid is null
{
  key patient_id,   //UHID
  key adm_id,
      full_name,
      adm_date,
      adm_time,
      payer,
      adm_status,
      _discharge.Zdischargeid
}
