@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS for IPD admission'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZMIS_IPD_ADMISSION
  //  as select from zipd_adm // For Siliguri Rollout Changes on 29.10.2025
  as select from ZHIMS_I_IPD_ADM
  association [*] to ZHIMS_I_PATIENT_REG    as _reg     on  $projection.patient_id = _reg.customerid
  association [1] to YCHECK_PATIENT_STATUS  as _patst   on  $projection.adm_id     = _patst.adm_id
                                                        and $projection.patient_id = _patst.patient_id

  association [*] to ZMIS_BED_ALLOCATION_C  as _item    on  $projection.patient_id = _item.PatientId
                                                        and $projection.adm_id     = _item.AdmId
  association [*] to YVH_MARGE_PACKAGE      as _pack    on  $projection.patient_id = _pack.patientId
                                                        and $projection.adm_id     = _pack.admid
  association [*] to ZHIMS_I_IPD_DISCH_SUMM as _summ    on  $projection.patient_id = _summ.patient_id
                                                        and $projection.adm_id     = _summ.adm_id
  association [*] to ZI_PAYER               as _offcode on  $projection.ofc_code = _offcode.offcode
  association [*] to ZVH_EXT_HOS_DOC        as _doc     on  $projection.adm_under = _doc.DoctorName

  association [*] to YVH_ERM_ADM_PROGDIAG   as _emrsht  on  $projection.adm_id = _emrsht.admno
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
  key   _pack.packname                                                               as admpack,
  key   _patst.diswardid,
  key   _patst.dischargeid,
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
        @UI.hidden: true
        eff_date,
        @UI.hidden: true
        eff_time,
        cast( case when ext_ref_doc is not initial and int_ref_doc is initial
        then ext_ref_doc
        when ext_ref_doc is initial and int_ref_doc is not initial
        then int_ref_doc
        else ''
        end as zext_doctor preserving type )                                         as ref_doc,
        //Changed by Anannya 23-02-2025
        cast(
        rtrim(
        concat( case when adm_under  is not initial then concat( adm_under,  ', ' ) else '' end,
        concat( case when adm_under2 is not initial then concat( adm_under2, ', ' ) else '' end,
        concat( case when adm_under3 is not initial then concat( adm_under3, ', ' ) else '' end,
        concat( case when adm_under4 is not initial then concat( adm_under4, ', ' ) else '' end,
            case when adm_under5 is not initial then concat( adm_under5, ' ' ) else '' end
        )))),
        ',' )
        as abap.char( 500 ) )                                                        as concatenated_doctor,
        adm_under,
        _doc.DoctorType                                                              as dept,
        //        adm_under2,
        //        adm_under3,
        //        //        concat_with_space( concat_with_space(adm_under,adm_under2, 1), adm_under3, 1)    as concatenated_doctor,
        //        concat(adm_under,concat(' ', concat(adm_under2, concat(' ',adm_under3)))) as concatenated_doctor,
        //        @ObjectModel.text.element:['chgbl_bed_typ']
        alloc_bed,
        chgbl_bed_typ,
        _item.currentbed,
        _item.currentbed1,
        _item.currentbed1TYPE,

        //        @ObjectModel.text.element:['currentBed_ty']
        case when _item.currentbed1 is not initial
        then _item.currentbed1
        else alloc_bed
        end                                                                          as CurrBed,

        case when _item.currentbed1TYPE is not initial
          then _item.currentbed1TYPE
          else chgbl_bed_typ
          end                                                                        as currentBed_ty,

        food,
        //        @UI.hidden: true
        @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_PAYER_NAME', entity.element: 'text', distinctValues: true,useForValidation: true }]
        @Consumption.filter:{multipleSelections: true, selectionType: #SINGLE}
        @EndUserText.label: 'Payer'
        case payer
        when 'ZCGH' then 'CGHS'
        when 'ZCOR' then 'Corporate'
        when 'ZIND' then 'Individual'
        when 'ZINS' then 'Insurance'
        when 'ZTPA' then 'TPA'
        when 'ZTPC' then 'TPA Corporate'
        when 'ZWBH' then 'WBHS'
        when 'ZPPN' then 'PPN'
        else
        ''
        end                                                                          as payer,
        payeruhid,
        //      division,
        //      tpa,
        ward_occ,
        _reg.zcity,
        _reg.zpin_code,
        _reg.zps,
        @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
        @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
        @UI.selectionField: [{ position: 100 }]
        @EndUserText.label: 'Location'
        _reg.zloc_detl,
        ins_com,
        tpa,
        pat_src,
        adm_status,
        daycare,
        bill_ipd,
        bill_phar,
        pat_impr,
        office,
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
        @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_CHECK_ALL_PAT_STATUS', entity.element: 'text', distinctValues: true,useForValidation: true }]
        @Consumption.filter:{multipleSelections: true, selectionType: #SINGLE}
        @EndUserText.label: 'Patient Status'
        _patst.fbillstatus,
        _emrsht.pro_diag,
        _reg,
        _patst,
        _pack,
        _item,
        _summ,
        _offcode,
        _doc,
        _emrsht
}
