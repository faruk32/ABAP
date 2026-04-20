@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bed Master For API'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_A_BED_API
  as select from zbed_master_dtld
{
  key bedid,
  key bed_type as BEDTYPE,
  key location,
      floor,
      ward_no  as WARDNO,
      ward_desc,
      availability
}
where
  dummystatus = ''
  and availability = 'AVAILABLE'
