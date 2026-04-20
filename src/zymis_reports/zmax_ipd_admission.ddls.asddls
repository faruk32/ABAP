@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Max IPD Admission no'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMAX_IPD_ADMISSION
  as select from ZHIMS_I_IPD_ADM as adm1
  association [1] to ZHIMS_I_IPD_ADM as _adm2 on  $projection.patient_id = _adm2.patient_id
                                              and $projection.adm_id     > _adm2.adm_id
{
  key patient_id,
  key adm_id,
      max (_adm2.adm_id) as sndadmission,
      _adm2

}
group by
  patient_id,
  adm_id
