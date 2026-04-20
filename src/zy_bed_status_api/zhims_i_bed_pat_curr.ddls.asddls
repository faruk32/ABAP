@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Current Patient on Bed Projection'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_BED_PAT_CURR
  as select from ZHIMS_I_BED_API    as _bed
    inner join   ZHIMS_BED_PAT_CURR as _pat on _bed.bedid = _pat.bed
  association [0..1] to zipd_discharge as _Disc  on  _Disc.zpatientid   = _pat.patient_id
                                                 and _Disc.zadmissionid = _pat.adm_id

  association [0..1] to zipd_fbill_hdr as _FBill on  _FBill.patient_id = _pat.patient_id
                                                 and _FBill.adm_id     = _pat.adm_id
                                                 and _FBill.status     = 'FINAL'
{

  key _bed.bedid,
      _bed.BEDTYPE,
      _bed.floor,
      _bed.location,
      _bed.WARDNO,
      //      _bed.availability,
      case
      when _bed.availability = 'OCCUPIED' and _Disc.zdischargeid is not null and _FBill.adm_id is null
      then 'DISCHARGE INITIATED'
      else _bed.availability end as Availability,
      _pat.patient_id,
      _pat.adm_id,
      _pat.adm_under
};
