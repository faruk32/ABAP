@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Doctor name for initial assesssment app'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_DOCNAMES_INIT
  as select from zipd_adm
{
  key adm_under as Doctor
}
union select from zipd_adm
{
  key adm_under2 as Doctor
}
union select from zipd_adm
{
  key adm_under3 as Doctor
}
union select from zipd_adm
{
  key adm_under4 as Doctor
}
union select from zipd_adm
{
  key adm_under5 as Doctor
}
