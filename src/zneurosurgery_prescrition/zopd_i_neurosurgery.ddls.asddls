@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Neurosurgery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZOPD_I_NEUROSURGERY
  as select from zneurosurg_pres as neurosurg

  /* 1. Restrict to maintained users only */
  inner join ZC_Userlocation     as uloc    on  uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location logic */
  inner join ZHIMS_I_PATIENT_REG as pat_reg on  pat_reg.customerid = neurosurg.patientid

                                            /* 3. Filter Logic */
                                            and (
                                               uloc.Location = pat_reg.zloc_detl -- Match City
                                               or uloc.Location = ''             -- Blank = All Access
                                            )

  composition [*] of ZHIMS_I_NEUROSURGERY_MED as _med
{
  key neurosurg.zuid,
  key neurosurg.opdbill,
      neurosurg.predata,
      neurosurg.patientname,
      neurosurg.patientid,
      neurosurg.gender,
      neurosurg.zage,
      neurosurg.zage_unit,
      neurosurg.payername,
      neurosurg.doctorname,
      neurosurg.payerhuid,
      neurosurg.chief_comp,
      neurosurg.hist_prest_illness,
      neurosurg.painscreening,
      neurosurg.painscore,
      neurosurg.painmanage,
      neurosurg.med_hist,
      neurosurg.fam_hist,
      neurosurg.soc_hist,
      neurosurg.curr_med,
      neurosurg.zphy_sbp,
      neurosurg.zphy_subp,
      neurosurg.zphy_prr,
      neurosurg.zphy_res,
      neurosurg.zphy_ht,
      neurosurg.zphy_wt,
      neurosurg.znutri_good,
      neurosurg.zappearance,
      neurosurg.zcard_ncpb_norm,
      neurosurg.zcadr_hrm_norm,
      neurosurg.zcard_npepi_norm,
      neurosurg.zcard_abnrm_fnd,
      neurosurg.zresp_nre_norm,
      neurosurg.zresp_coa_norm,
      neurosurg.zresp_cop_norm,
      neurosurg.zresp_abnrm_fnd,
      neurosurg.zosef,
      neurosurg.zhandedness,
      neurosurg.zmen_state,
      neurosurg.zgcs,
      neurosurg.zeo,
      neurosurg.zbvr,
      neurosurg.zbmr,
      neurosurg.zhead,
      neurosurg.zspeech,
      neurosurg.zolfaction,
      neurosurg.zcurnival_nurve,
      neurosurg.zcurnival_note,
      neurosurg.zbiceps,
      neurosurg.zsupinator,
      neurosurg.ztriceps,
      neurosurg.zknee,
      neurosurg.zankle,
      neurosurg.zplantar,
      neurosurg.zabdominal,
      neurosurg.zpathological,
      neurosurg.zcoordination,
      neurosurg.zspine,
      neurosurg.zpnaa,
      neurosurg.zsomi,
      neurosurg.zmuscu,
      neurosurg.diagnosis,
      neurosurg.investigation,
      neurosurg.med_advice,
      neurosurg.hospitalization,
      neurosurg.elos,
      neurosurg.remarks,
      neurosurg.allergy,
      neurosurg.others,
      neurosurg.fdate,
      neurosurg.attachment,
      neurosurg.mimetype,
      neurosurg.filename,
      @Semantics.user.createdBy: true
      neurosurg.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      neurosurg.zcreatedat,
      @Semantics.user.lastChangedBy: true
      neurosurg.zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      neurosurg.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      neurosurg.zlastchanged,
      _med
}
