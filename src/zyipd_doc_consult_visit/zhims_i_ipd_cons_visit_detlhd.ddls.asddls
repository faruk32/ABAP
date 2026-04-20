@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View Consultation Visit Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_IPD_CONS_VISIT_DETLHD
  as select from    zipd_adm         as adm
    inner join      ZHIMS_I_DOC_SIGN as user on  (
        user.doctorname                                            = adm.adm_under
        or user.doctorname                                         = adm.adm_under2
        or user.doctorname                                         = adm.adm_under3
        or user.doctorname                                         = adm.adm_under4
        or user.doctorname                                         = adm.adm_under5
      )
                                             and user.doctoruserid = $session.user
  // --- 1. Join to check for existence in Discharge Table ---
    left outer join zipd_disward     as dis  on  dis.patientid   = adm.patient_id
                                             and dis.admissionid = adm.adm_id
  composition [0..*] of ZHIMS_I_IPD_CONS_VISIT_DETLITM as _condtl
{
  key adm.patient_id,
  key adm.adm_id,
      adm.zdob,
      adm.zage,
      adm.zage_unit,
      adm.zblood_grp,
      adm.zgender,
      adm.full_name,
      adm.adm_date,
      adm.adm_time,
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
      adm.food,
      adm.payeruhid,
      adm.con_attachment,
      adm.con_mimetype,
      adm.con_filename,
      adm.zlastchanged,
      adm.zlcllastchanged,
      _condtl // Make association public
}
// --- 2. Filter: Only keep rows where NO discharge record was found (IS NULL) ---
where
  dis.patientid is null
