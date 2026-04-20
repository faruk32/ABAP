@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VALUE HELP FOR ADMISSION PATIENT'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZVH_ADM_PAT_DETAILS
    as select from ZHIMS_I_IPD_ADM
//  as select from zipd_adm
  association [*] to ZHIMS_I_PATIENT_REG    as _reg     on  $projection.patient_id = _reg.customerid
  association [*] to ZMIS_BED_ALLOCATION_C  as _item    on  $projection.patient_id = _item.PatientId
                                                        and $projection.adm_id     = _item.AdmId
  association [*] to ZHIMS_I_IPD_DISCH_SUMM as _summ    on  $projection.patient_id = _summ.patient_id
                                                        and $projection.adm_id     = _summ.adm_id
  association [*] to ZI_PAYER               as _offcode on  $projection.ofc_code = _offcode.offcode
  association [*] to ZVH_EXT_HOS_DOC        as _doc     on  $projection.adm_under = _doc.DoctorName
{
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
  key   patient_id,
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
  key   adm_id,
  key   _item.slno,

        //      zdob,
        zage,
        @ObjectModel.text.element: [ 'zage' ]
        zage_unit,
        //      zblood_grp,
        //      zgender,
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
        full_name,
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
        adm_date,
        adm_time,
        eff_date,
        eff_time,
        cast( case when ext_ref_doc is not initial and int_ref_doc is initial
        then ext_ref_doc
        when ext_ref_doc is initial and int_ref_doc is not initial
        then int_ref_doc
        else ''
        end as zext_doctor preserving type )                                         as ref_doc,
        //Changed by Anannya 23-02-2025
        cast( case when adm_under is not initial and adm_under2 is initial and adm_under3 is initial
                    then  adm_under
                  when adm_under2 is not initial and adm_under is not initial and adm_under3 is initial
                     then concat (adm_under,concat(',',adm_under2))
                  when adm_under3 is not initial and adm_under2 is not initial and adm_under is not initial
                  then concat(adm_under,concat(',', concat(adm_under2, concat(',',adm_under3))))

                  else ''
            end  as abap.char( 200 ) )                                               as concatenated_doctor,

        adm_under,
        _doc.DoctorType                                                              as dept,
        //        adm_under2,
        //        adm_under3,
        //        //        concat_with_space( concat_with_space(adm_under,adm_under2, 1), adm_under3, 1)    as concatenated_doctor,
        //        concat(adm_under,concat(' ', concat(adm_under2, concat(' ',adm_under3)))) as concatenated_doctor,
        alloc_bed,
        _item.currentbed,

        _item.currentbed1,
        _item.currentbed1TYPE,
        food,
        //        @UI.hidden: true
        payer,
        payeruhid,
        //      division,
        //      tpa,
        ward_occ,
        _reg.zcity,
        _reg.zpin_code,
        _reg.zps,
        _reg.zloc_detl,
        ins_com,
        pat_src,
        adm_status,
        bill_ipd,
        bill_phar,
        pat_impr,
        ofc_code,
        _offcode.area,
        _offcode.desig,
        _offcode.yadd,
        _summ.diag,
        kp_fname,
        kp_mname,
        kp_lname,
        concat_with_space( concat_with_space(kp_fname, kp_mname, 1), kp_lname, 1)    as concatenated_kpname,
        kp_phone,
        kp2_fname,
        kp2_mname,
        kp2_lname,
        concat_with_space( concat_with_space(kp2_fname, kp2_mname, 1), kp2_lname, 1) as concatenated_kp2name,
        kp2_phone,
        rel_fname,
        rel_mname,
        rel_lname,
        concat_with_space( concat_with_space(rel_fname, rel_mname, 1), rel_lname, 1) as concatenated_Guardianname,
        rel_phone,
        diswflag,
        _reg,
        _item,
        _summ,
        _offcode,
        _doc
}
