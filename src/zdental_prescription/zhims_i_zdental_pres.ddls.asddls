@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dental Prescription'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define root view entity zhims_i_zdental_pres
  as select from zdental_pres        as dental

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = dental.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match City
                                                  or uloc.Location    = ''                -- Blank = All Access
                                                )

  composition [1..*] of ZHIMS_I_ZOPD_DENTAL_MED as _med

  association [1]    to zopd_bill                  as _opd       on dental.opd_bill = _opd.opd_bill
  association [0..1] to zhims_i_OPDBill_Patient as _patient      on dental.opd_bill = _patient.opd_bill
  association [1]    to zopd_nurse_presc           as _nursing_p on dental.opd_bill = _nursing_p.opdbill
{
  key dental.zuid,
  key dental.opd_bill,
      dental.predata,
      dental.payerhuid,
      dental.patientname        as Patientname,
      dental.payername          as Payername,
      dental.gender             as Gender,
      dental.age                as Age,
      dental.ageunit            as Ageunit,
      dental.patientid          as Patientid,
      dental.opddate            as Opddate,
      dental.doctorname         as Doctorname,
      dental.doctorid           as Doctorid,
      dental.chief_comp         as chiefcomp,
      dental.hist_prest_illness as histprestillness,
      dental.painscreening      as Painscreening,
      dental.painscore          as Painscore,
      dental.painmanage         as Painmanage,
      dental.med_hist           as medhist,
      dental.fam_hist           as famhist,
      dental.soc_hist           as sochist,
      dental.curr_med           as currmed,
      dental.el,
      dental.dl,
      dental.cl,
      dental.bl,
      dental.al,
      dental.ar,
      dental.br,
      dental.cr,
      dental.dr,
      dental.er,
      dental.l8,
      dental.l7,
      dental.l6,
      dental.l5,
      dental.l4,
      dental.l3,
      dental.l2,
      dental.l1,
      dental.r8,
      dental.r7,
      dental.r6,
      dental.r5,
      dental.r4,
      dental.r3,
      dental.r2,
      dental.r1,
      dental.c16,
      dental.c11,
      dental.c26,
      dental.c46,
      dental.c31,
      dental.c36,
      dental.oral_hyg_sts       as OralHygSts,
      dental.st_examin          as StExamin,
      dental.tmj_examin         as TmjExamin,
      dental.eo_examin          as EoExamin,
      dental.f_diagnosis        as FDiagnosis,
      dental.investigation      as Investigation,
      dental.treatment          as Treatment,
      dental.hospitalization    as Hospitalization,
      dental.stay               as Stay,
      dental.remarks,
      dental.allergy,
      dental.others,
      dental.fdate,
      dental.zdate,
      dental.ztime,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      dental.attachment,
      @Semantics.mimeType: true
      dental.mimetype,
      dental.filename,
      @Semantics.user.createdBy: true
      dental.zcreatedby         as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      dental.zcreatedat         as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      dental.zchngdby           as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      dental.zlcllastchanged    as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      dental.zlastchanged       as Zlastchanged,

      _nursing_p,
      _opd,
      _patient,
      _med
}
