@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Office Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_OFFICE_CODE
  as select from zipd_discharge
  association [*] to zipd_adm as _adm     on $projection.zpatientid = _adm.patient_id
  association [*] to ZI_PAYER as _offcode on $projection.ofc_code = _offcode.offcode
{
  key zadmissionid,
  key zpatientid,
  key zdischargeid,
      zpatientname,
      zdischargedesc,
      zdate,
      ztime,
      zeffectdt,
      zeffecttime,
      //  key patient_id,
      //  key adm_id,
      //      zdob,
      _adm.zage,
      _adm.zage_unit,
      _adm.zblood_grp,
      _adm.zgender,
      _adm.full_name,
      _adm.adm_date,
      _adm.adm_time,
      _adm.eff_date,
      _adm.eff_time,
      _adm.ext_ref_doc,
      _adm.int_ref_doc,
      _adm.adm_under,
      _adm.adm_under2,
      _adm.adm_under3,
      _adm.alloc_bed,
      _adm.chgbl_bed_typ,
      _adm.payer,
      _adm.payeruhid,
      _adm.payerid,
      _adm.division,
      _adm.tpa,
      _adm.ward_occ,
      _adm.ins_com,
      _adm.pat_src,
      _adm.adm_status,
      _adm.bill_ipd,
      _adm.zcnslr,
      _adm.pat_type,
      _adm.pat_impr,
      _adm.ofc_code,
      _adm,
//      payer_cat,
//      _offcode.area,
//      _offcode.desig,
//      _offcode.yadd,
      _offcode
}
