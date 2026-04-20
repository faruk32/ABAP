@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition of Clear Slip Registration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZCLEAR_I_SLIP_REG
  as select from zipd_adm
{
  key patient_id as PatientId,
  key adm_id     as AdmId,
      full_name  as FullName,
      alloc_bed  as zallocbed,
      adm_under  as admunder,
      payer      as payer

}
