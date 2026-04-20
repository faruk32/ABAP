@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Current Patient on Bed'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_BED_PAT_CURR
  as select distinct from ZHIMS_LAST_PATIENT_BED_API
{
  key patient_id,
  key adm_id,
  key Zdischargeid,
  key Diswardid,
  key alloc_bed,
  key currentbed1 as bed,
  key currentbed1TYPE,
      //      concatenated_doctor,
      adm_under
      //      concatenated_kpname,
}
//where
//  currentbed1 <> ''
