@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bed Status Discripency'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_D_BED_STATUS
  as select from ZHIMS_C_BED_STATUS
{
  key bedid,
      BEDTYPE,
      floor,
      location,
      WARDNO,
      availability,
      patient_id,
      adm_id,
      adm_under
}
where
      availability = 'OCCUPIED'
  and patient_id is null
