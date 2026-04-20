@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Provisional Diagonasis Of EMR Sheet'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_EMR_PROG_DIAG
  as select from YVH_EMR_NO
  association [*] to zemr_nrl_treat as _emr on  $projection.patientId   =  _emr.patientid
                                            and $projection.admdate     >= _emr.zdate
                                            and $projection.beforeadmdt <  _emr.zdate

{
  key patientId,
  key admno,
      admdate,
      beforeadmdt,
     max( _emr.emrno ) as extemr,
      _emr
} group by patientId, admno, admdate, beforeadmdt
