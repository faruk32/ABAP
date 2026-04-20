@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Patient Registration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSHIFT_I_PATIENT_REG
  as select from zipd_adm
{
  key patient_id as PatientId,
  key adm_id     as AdmId,
      adm_date   as AdmDate,
      full_name  as FullName,
      adm_under  as admunder,
      zage       as age,
      zgender    as gender
}
