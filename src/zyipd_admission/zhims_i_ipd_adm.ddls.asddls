@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD Admission Basic View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.semanticKey: [ 'patient_id' ]
//@Metadata.allowExtensions: true
//@Search.searchable: true
define root view entity ZHIMS_I_IPD_ADM
  as select from zipd_adm            as adm
  //  ************************************** 
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = adm.patient_id
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = pat_reg.zloc_detl
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and pat_reg.zloc_detl = 'KOLKATA'
                                                    or pat_reg.zloc_detl  = 'SILIGURI'
                                                  )
                                                )
    composition [0..*] of ZHIMS_I_IPD_ADM_LOG as _log                                            
{
  key adm.patient_id,
  key adm.adm_id,
      upper(pat_reg.zloc_detl) as location,
      adm.zdob,
      adm.zage,
      adm.zage_unit,
      //      concat(zage, zage_unit) as concatenated_age,
      adm.zblood_grp,
      adm.zgender,
      adm.full_name,
      adm.adm_date,
      adm.adm_time,
      adm.eff_date,
      adm.eff_time,
      adm.fr_name,
      adm.kp_fname,
      adm.kp_mname,
      adm.kp_lname,
      adm.kp_age,
      adm.kp_phone,
      adm.kp2_fname,
      adm.kp2_mname,
      adm.kp2_lname,
      adm.kp2_age,
      adm.kp2_phone,
      adm.lcl_strt,
      adm.lcl_loc,
      adm.lcl_pin,
      adm.lcl_phone,
      adm.lcl_mobile,
      adm.rel,
      adm.rel_fname,
      adm.rel_mname,
      adm.rel_lname,
      adm.rel_strt,
      adm.rel_loc,
      adm.rel_city,
      adm.rel_pin,
      adm.rel_phone,
      adm.rel_mobile,
      adm.ext_ref_doc,
      adm.int_ref_doc,
      adm.adm_under,
      adm.adm_underid,
      adm.docdept,
      adm.adm_under2,
      adm.adm_under2id,
      adm.adm_under3,
      adm.adm_under3id,
      adm.adm_under4,
      adm.adm_under4id,
      adm.adm_under5,
      adm.adm_under5id,
      adm.alloc_bed,
      adm.chgbl_bed_typ,
      adm.chgbl_rate_typ,
      adm.occup,
      adm.card_no,
      adm.name_on_card,
      adm.retired,
      adm.ent,
      adm.office,
      adm.food,
      adm.mwater,
      adm.news_paper,
      adm.payer,
      @ObjectModel.text.element: [ 'payerid' ]
      adm.payeruhid,
      adm.payerid,
      adm.division,
      adm.tpa,
      adm.ward_occ,
      adm.ins_com,
      adm.pat_src,
      adm.adm_status,
      adm.bill_ipd,
      adm.bill_phar,
      adm.card_type,
      adm.dcard_no,
      adm.zcnslr,
      adm.pat_type,
      adm.pat_impr,
      adm.ofc_code,
      adm.uhid,
      adm.inq,
      adm.payer_cat,
      adm.daycare,
      adm.diswflag,
      pat_reg.zloc_detl,
      adm.attachment,
      adm.mimetype,
      adm.filename,
      adm.striker_attachment,
      adm.striker_mimetype,
      adm.striker_filename,
      @Semantics.user.createdBy: true
      adm.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      adm.zcreatedat,
      @Semantics.user.lastChangedBy: true
      adm.zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      adm.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      adm.zlastchanged,
      _log
      
}
