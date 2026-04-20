@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Urology'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_ZOPD_UROLOGY
  as select from zopd_urology as uro

  /* 1. Restrict to maintained users only */
  inner join ZC_Userlocation     as uloc    on  uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location data */
  inner join ZHIMS_I_PATIENT_REG as pat_reg on  pat_reg.customerid = uro.patientid

                                            /* 3. Filter Logic */
                                            and (
                                               uloc.Location = pat_reg.zloc_detl -- Match City
                                               or uloc.Location = ''             -- Blank = All Access
                                            )

  composition [*] of ZHIMS_I_ZOPD_UROLOGY_MED as _child
{
  key uro.zuuid           as Zuuid,
  key uro.opdbill         as Opdbill,
      uro.predata,
      uro.patientname     as Patientname,
      uro.payername       as Payername,
      uro.gender          as Gender,
      uro.age             as Age,
      uro.ageunit         as Ageunit,
      uro.patientid       as Patientid,
      uro.opddate         as Opddate,
      uro.doctorname      as Doctorname,
      uro.doctorid        as Doctorid,
      uro.chiefcomp       as Chiefcomp,
      uro.histprill       as Histprill,
      uro.allergy         as Allergy,
      uro.painscrn        as Painscrn,
      uro.painscore       as Painscore,
      uro.painmanage      as Painmanage,
      uro.pamedhist       as Pamedhist,
      uro.famiyhist       as Famiyhist,
      uro.socialhist      as Socialhist,
      uro.currmed         as Currmed,
      uro.phybp           as Phybp,
      uro.phytemp         as Phytemp,
      uro.phyres          as Phyres,
      uro.phypulse        as Phypulse,
      uro.phyreh          as Phyreh,
      uro.phychar         as Phychar,
      uro.phynote         as Phynote,
      uro.genappear       as Genappear,
      uro.develop_his     as Develophis,
      uro.nutition        as Nutition,
      uro.prognosis       as Prognosis,
      uro.necktender      as Necktender,
      uro.neckthryom      as Neckthryom,
      uro.neckab          as Neckab,
      uro.cardrr          as Cardrr,
      uro.cardperi        as Cardperi,
      uro.cardab          as Cardab,
      uro.skinras         as Skinras,
      uro.skinab          as Skinab,
      uro.lymneck         as Lymneck,
      uro.lymaxill        as Lymaxill,
      uro.lymgroin        as Lymgroin,
      uro.lymab           as Lymab,
      uro.respnorm        as Respnorm,
      uro.respclear       as Respclear,
      uro.respab          as Respab,
      uro.neuroapp        as Neuroapp,
      uro.neuroox3        as Neuroox3,
      uro.neuroab         as Neuroab,
      uro.genanus         as Genanus,
      uro.genrashs        as Genrashs,
      uro.genepid         as Genepid,
      uro.gentest         as Gentest,
      uro.genureth        as Genureth,
      uro.genpenli        as Genpenli,
      uro.genprost        as Genprost,
      uro.genrenal        as Genrenal,
      uro.genrect         as Genrect,
      uro.genab           as Genab,
      uro.gasabdo         as Gasabdo,
      uro.gashepat        as Gashepat,
      uro.gashern         as Gashern,
      uro.gasguia         as Gasguia,
      uro.gasab           as Gasab,
      uro.othcomm         as Othcomm,
      uro.provdia         as Provdia,
      uro.invstpl         as Invstpl,
      uro.maintreat       as Maintreat,
      uro.hosreq          as Hosreq,
      uro.hosest          as Hosest,
      uro.remarks         as Remarks,
      uro.followdt        as Followdt,
      uro.zdate           as Zdate,
      uro.ztime           as Ztime,
      uro.attachment      as Attachment,
      uro.mimetype        as Mimetype,
      uro.filename        as Filename,
      @Semantics.user.createdBy: true
      uro.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      uro.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      uro.zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      uro.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      uro.zlastchanged    as Zlastchanged,
      
      _child
}
