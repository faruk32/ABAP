@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bed type for Final bill list4'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity ZFBILL_IV_BEDTYPE
  as select from zipd_bed_item
  association [1] to zbed_master_dtld as _bedty on $projection.presentbedid = _bedty.bedid
{
  key patient_id,
  key adm_id,
  key sl_no,
      presentbedid,
      presentbed,
      changablebedid,
      changablebed,
      fromdt,
      todt,
      eff_time,
      noofdays,
      _bedty.bed_type as Bedtype,
      _bedty


}
