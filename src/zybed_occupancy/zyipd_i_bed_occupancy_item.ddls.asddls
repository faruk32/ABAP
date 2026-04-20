@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Bed Occupancy Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZYIPD_I_BED_OCCUPANCY_ITEM
  as select distinct from zipd_bed_item
{
  key presentbedid as Presentbedid,
  presentbed   as Presentbed,
  //        pre_rate_typ    as PreRateTyp,
  //        changablebedid  as Changablebedid,
  //        changablebed    as Changablebed,
  fromdt       as Fromdt,
  todt         as Todt,
  eff_time     as EffTime


} 
