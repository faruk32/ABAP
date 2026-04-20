@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for IPD Package Service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity YVH_IPD_PACK_SERVICE
  as select  from zipd_adm   as adm
    left outer join       zpatbh_spr as spr on  adm.patient_id = spr.patientid
                                            and adm.adm_id     = spr.admid
    left outer join       zpatbh_bed as bed on  adm.patient_id = bed.patientid
                                            and adm.adm_id     = bed.admid
    left outer join       zpatbh_doc as doc on  adm.patient_id = doc.patientid
                                            and adm.adm_id     = doc.admid
    left outer join       zpatbh_ot  as ot  on  adm.patient_id = ot.patientid
                                            and adm.adm_id     = ot.admid
  //  association [1] to ZHIMS_I_PAT_BH_SPR as _spr on  $projection.patient_id = _spr.Patientid
  //                                                and $projection.adm_id     = _spr.Admid
  //  association [1] to ZHIMS_I_PAT_BH_DOC as _doc on  $projection.patient_id = _doc.Patientid
  //                                                and $projection.adm_id     = _doc.Admid
  //  association [1] to ZHIMS_I_Pat_BH_BED as _bed on  $projection.patient_id = _bed.Patientid
  //                                                and $projection.adm_id     = _bed.Admid
  //  association [1] to ZHIMS_I_PAT_BH_OT  as _ot  on  $projection.patient_id = _ot.Patientid
  //                                                and $projection.adm_id     = _ot.Admid
{
  key adm.patient_id,
  key adm.adm_id,
  key spr.itmno       as spritem,
  key bed.itmno       as beditem,
  key doc.itmno       as docitem,
  key ot.itmno        as otitem,

      case
               when spr.matdesc is not initial
               then spr.matdesc

                     when bed.matdesc is not initial
                     then bed.matdesc
                     when doc.matdesc is not initial
                     then doc.matdesc
                     when ot.matdesc is not initial
                     then ot.matdesc
               else ''
                end   as MatDesc,
      case
               when spr.matnr is not initial
               then spr.matnr
                     when bed.matnr is not initial
                     then bed.matnr
                     when doc.matnr is not initial
                     then doc.matnr
                     when ot.matnr is not initial
                     then ot.matnr
                else ''
                end   as Matnr,



      adm.eff_date    as Effectdate,
      spr.currentdate as sprdate,
      bed.currentdate as beddate,
      doc.currentdate as docdate,
      ot.currentdate  as otdate
}
where
     spr.itmno is not initial
  or doc.itmno is not initial
  or bed.itmno is not initial
  or ot.itmno  is not initial
