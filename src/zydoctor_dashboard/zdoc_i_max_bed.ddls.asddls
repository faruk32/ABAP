@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Max Sl No Bed'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDOC_I_MAX_BED
  as select from ZHIMS_I_IPD_BED_ITEM
{
  key PatientId,
  key AdmId,
      max( SlNo ) as SlNo
}
group by
  PatientId,
  AdmId
