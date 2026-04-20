@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Last Patient Bed API'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_LAST_PATIENT_BED_API
  as select distinct from ZHIMS_ADM_PAT_DETAILS_API
  association [1] to ZHIMS_I_IPD_DISCHARGE as _discharge on  $projection.adm_id     = _discharge.Zadmissionid
                                                         and $projection.patient_id = _discharge.Zpatientid
  association [1] to ZHIMS_I_IPD_DISWARD   as _disward   on  $projection.adm_id     = _disward.Admissionid
                                                         and $projection.patient_id = _disward.Patientid
  //  association [1] to zbed_master_dtld      as _allocbed  on  $projection.alloc_bed = _allocbed.bedid

  //  association [1] to ZHIMS_I_ZIPD_FBILL_HDR as _Final     on  $projection.patient_id = _Final.PatientId


{
  key       patient_id,
  key       adm_id, //4
  key       _discharge.Zdischargeid,
  key       _disward.Diswardid,
  key       alloc_bed,
  key       currentbed1,
  key       currentbed1TYPE,
            FormDate,
            ToDate,
            Efftime,

            full_name, //3
            adm_date,
            adm_time,
            eff_date,  //5
            eff_time,

            adm_under, //6
            diswflag,

            _discharge,
            _disward

}
where
  _disward.Diswardid is null
