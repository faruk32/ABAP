@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Admission Id Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZIPD_ADM_VH
  as select from ZHIMS_I_IPD_ADM
  association [1] to ZHIMS_I_IPD_DISCHARGE as _DIS on  $projection.AdmissionId = _DIS.Zadmissionid
                                                   and $projection.UHID        = _DIS.Zpatientid
{
  key    patient_id        as UHID,
  key    adm_id            as AdmissionId,
  key    _DIS.Zdischargeid as dischargeid,
         full_name         as FullName,
         adm_date          as AdmissionDate,
         eff_date          as EffectiveFrom,
         fr_name           as RelationName,
         payer             as Payer,
         alloc_bed         as BedNumber,
         lcl_strt          as Street,
         _DIS

}
