@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Admission Patient Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_ADM_PAT_DETAILS_API
  as select from zipd_adm
  association [*] to ZHIMS_I_PATIENT_REG        as _reg  on  $projection.patient_id = _reg.customerid
  association [*] to ZMIS_BED_ALLOCATION__C_API as _item on  $projection.patient_id = _item.PatientId
                                                         and $projection.adm_id     = _item.AdmId
  association [*] to ZHIMS_I_IPD_DISCH_SUMM     as _summ on  $projection.patient_id = _summ.patient_id
                                                         and $projection.adm_id     = _summ.adm_id
  //  association [*] to ZI_PAYER               as _offcode on  $projection.ofc_code = _offcode.offcode
  //  association [*] to ZVH_EXT_HOS_DOC        as _doc     on  $projection.adm_under = _doc.DoctorName
{
  key   patient_id,
  key   adm_id,
  key   _item.slno,
        _reg.concatenated_name as full_name,
//        _reg.zage,
        adm_date,
        adm_time,
        eff_date,
        eff_time,


        adm_under,
        alloc_bed,
        _item.currentbed,
        _item.FormDate,
        _item.ToDate,
        _item.Efftime,

        _item.currentbed1,
        _item.currentbed1TYPE,
        food,
        //        @UI.hidden: true
        payer,
        payeruhid,
        ward_occ,
        diswflag,
        _summ.diag,
        _reg,
        _item,
        _summ
} 
where diswflag = ''
