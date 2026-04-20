@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD ADM Patient Details Consumption'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZDOC_C_IPD_ADM
  as select from ZDOC_I_IPD_ADM
{
  key patient_id,
  key adm_id,
      location,
      zage,
      full_name,
      adm_date,
      Status,
      Changablebedid,
      adm_under,
      adm_under2,
      adm_under3,
      adm_under4,
      adm_under5,
      alloc_bed,
      payeruhid,
      zloc_detl
}
