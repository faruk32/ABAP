@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD ADM Patient Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDOC_I_IPD_ADM
  as select from ZHIMS_I_IPD_ADM        as _pat

    inner join   ZDOC_I_IPD_DOC         as _doc    on _doc.DoctorName = _pat.adm_under
                                                   or _doc.DoctorName = _pat.adm_under2
                                                   or _doc.DoctorName = _pat.adm_under3
                                                   or _doc.DoctorName = _pat.adm_under4
                                                   or _doc.DoctorName = _pat.adm_under5
    inner join   ZHIMS_I_ZIPD_FBILL_HDR as _final  on  _final.PatientId = _pat.patient_id
                                                   and _final.AdmId     = _pat.adm_id
    inner join   ZDOC_I_MAX_BED         as _maxbed on  _maxbed.PatientId = _pat.patient_id
                                                   and _maxbed.AdmId     = _pat.adm_id
    inner join   ZHIMS_I_IPD_BED_ITEM   as _bed    on  _bed.PatientId = _pat.patient_id
                                                   and _bed.AdmId     = _pat.adm_id
                                                   and _bed.SlNo      = _maxbed.SlNo






{
  key _pat.patient_id,
  key _pat.adm_id,
      _pat.location,
      //      _pat.zdob,
      _pat.zage,
      //      _pat.zage_unit,
      //      _pat.zblood_grp,
      //      _pat.zgender,
      _pat.full_name,
      _pat.adm_date,
      _final.Status,
      _bed.Changablebedid,
      //      case
      //      when _final.Status is not null then _final.Status
      //      else null //_prov.Status
      //      end as Status,
      //      _pat.adm_time,
      //      _pat.eff_date,
      //      _pat.eff_time,
      //      _pat.fr_name,
      //      _pat.kp_fname,
      //      _pat.kp_mname,
      //      _pat.kp_lname,
      //      _pat.kp_age,
      //      _pat.kp_phone,
      //      _pat.kp2_fname,
      //      _pat.kp2_mname,
      //      _pat.kp2_lname,
      //      _pat.kp2_age,
      //      _pat.kp2_phone,
      //      _pat.lcl_strt,
      //      _pat.lcl_loc,
      //      _pat.lcl_pin,
      //      _pat.lcl_phone,
      //      _pat.lcl_mobile,
      //      _pat.rel,
      //      _pat.rel_fname,
      //      _pat.rel_mname,
      //      _pat.rel_lname,
      //      _pat.rel_strt,
      //      _pat.rel_loc,
      //      _pat.rel_city,
      //      _pat.rel_pin,
      //      _pat.rel_phone,
      //      _pat.rel_mobile,
      //      _pat.ext_ref_doc,
      //      _pat.int_ref_doc,
      _pat.adm_under,
      //      _pat.adm_underid,
      //      _pat.docdept,
      _pat.adm_under2,
      //      _pat.adm_under2id,
      _pat.adm_under3,
      //      _pat.adm_under3id,
      _pat.adm_under4,
      //      _pat.adm_under4id,
      _pat.adm_under5,
      //      _pat.adm_under5id,
      _pat.alloc_bed,
      //      _pat.chgbl_bed_typ,
      //      _pat.chgbl_rate_typ,
      //      _pat.occup,
      //      _pat.card_no,
      //      _pat.name_on_card,
      //      _pat.retired,
      //      _pat.ent,
      //      _pat.office,
      //      _pat.food,
      //      _pat.mwater,
      //      _pat.news_paper,
      //      _pat.payer,
      _pat.payeruhid,
      //      _pat.payerid,
      //      _pat.division,
      //      _pat.tpa,
      //      _pat.ward_occ,
      //      _pat.ins_com,
      //      _pat.pat_src,
      //      _pat.bill_ipd,
      //      _pat.bill_phar,
      //      _pat.card_type,
      //      _pat.dcard_no,
      //      _pat.zcnslr,
      //      _pat.pat_type,
      //      _pat.pat_impr,
      //      _pat.ofc_code,
      //      _pat.uhid,
      //      _pat.inq,
      //      _pat.payer_cat,
      _pat.zloc_detl

}
