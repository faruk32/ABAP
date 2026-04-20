@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Pulmonology'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_ZOPD_PULMONOLOGY
  as select from zopd_pulmonology    as pulmo

  /* 1. Restrict to maintained users only */
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location logic */
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = pulmo.patientid

    /* 3. Filter Logic */
                                                and(
                                                  uloc.Location       = pat_reg.zloc_detl -- Match Location
                                                  or uloc.Location    = ''                -- Blank sees ALL
                                                )

  composition [*] of ZHIMS_I_ZOPD_PULNOMOLOGY_MED as _child
{
  key pulmo.zuuid           as Zuuid,
  key pulmo.opdbill         as Opdbill,
      pulmo.fetchm          as fetchm,
      pulmo.patientname     as Patientname,
      pulmo.payername       as Payername,
      pulmo.gender          as Gender,
      pulmo.age             as Age,
      pulmo.ageunit         as Ageunit,
      pulmo.patientid       as Patientid,
      pulmo.opddate         as Opddate,
      pulmo.doctorname      as Doctorname,
      pulmo.doctorid        as Doctorid,
      pulmo.chiefcomp       as Chiefcomp,
      pulmo.histprill       as Histprill,
      pulmo.allergy         as Allergy,
      pulmo.painscrn        as Painscrn,
      pulmo.painscore       as Painscore,
      pulmo.painmanage      as Painmanage,
      pulmo.pamedhist       as Pamedhist,
      pulmo.famiyhist       as Famiyhist,
      pulmo.socialhist      as Socialhist,
      pulmo.currmed         as Currmed,
      pulmo.phybp           as Phybp,
      pulmo.phytemp         as Phytemp,
      pulmo.phyres          as Phyres,
      pulmo.phypulse        as Phypulse,
      pulmo.phyreh          as Phyreh,
      pulmo.phychar         as Phychar,
      pulmo.phynote,
      pulmo.genappear       as Genappear,
      pulmo.develop_his,
      pulmo.nutition,
      pulmo.prognosis,
      pulmo.thromuco        as Thromuco,
      pulmo.throturb        as Throturb,
      pulmo.throteeth       as Throteeth,
      pulmo.throerythe      as Throerythe,
      pulmo.throab          as Throab,
      pulmo.necktrach       as Necktrach,
      pulmo.neckfrom        as Neckfrom,
      pulmo.neckthyroid     as Neckthyroid,
      pulmo.neckveins       as Neckveins,
      pulmo.neckab          as Neckab,
      pulmo.respeffort      as Respeffort,
      pulmo.resptend        as Resptend,
      pulmo.resppercu       as Resppercu,
      pulmo.respauscult     as Respauscult,
      pulmo.respoexpan      as Respoexpan,
      pulmo.respsounds      as Respsounds,
      pulmo.respab          as Respab,
      pulmo.gastroabdo      as Gastroabdo,
      pulmo.gastronohep     as Gastronohep,
      pulmo.gastroab        as Gastroab,
      pulmo.cardauscult     as Cardauscult,
      pulmo.cardexamin      as Cardexamin,
      pulmo.cardab          as Cardab,
      pulmo.extremdigital   as Extremdigital,
      pulmo.extremfrom      as Extremfrom,
      pulmo.extremab        as Extremab,
      pulmo.provdia         as Provdia,
      pulmo.invstpl         as Invstpl,
      pulmo.maintreat       as Maintreat,
      pulmo.hosreq          as Hosreq,
      pulmo.hosest          as Hosest,
      pulmo.remarks         as Remarks,
      pulmo.followdt        as Followdt,
      pulmo.zdate           as Zdate,
      pulmo.ztime           as Ztime,
      pulmo.attachment      as Attachment,
      pulmo.mimetype        as Mimetype,
      pulmo.filename        as Filename,
      @Semantics.user.createdBy: true
      pulmo.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      pulmo.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      pulmo.zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      pulmo.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      pulmo.zlastchanged    as Zlastchanged,
      _child
}
