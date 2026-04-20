@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Add provisional diagonasis for amd list'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_ERM_ADM_PROGDIAG
  as select from YVH_EMR_PROG_DIAG
  association [*] to zemr_nrl_treat as _prog on  $projection.patientId = _prog.patientid
                                             and $projection.extemr    = _prog.emrno
{
  key patientId,
  key admno,
      admdate,
      beforeadmdt,
      extemr,
      _prog.pro_diag,
      _prog
}
