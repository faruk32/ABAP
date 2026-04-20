@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Current Patient on Bed Projection'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_C_BED_STATUS
  as select from    ZHIMS_I_BED_API    as _bed
    left outer join ZHIMS_BED_PAT_CURR as _pat on _bed.bedid = _pat.bed
{

  key _bed.bedid,
      _bed.BEDTYPE,
      _bed.floor,
      _bed.location,
      _bed.WARDNO,
      _bed.availability,
      _pat.patient_id,
      _pat.adm_id,
      _pat.adm_under
}

