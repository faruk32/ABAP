@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Neonatology'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_OPD_ZNEONATOLOGY_P
  as select from zneonatology_p as neon

  /* 1. Restrict to maintained users only */
  inner join ZC_Userlocation     as uloc    on  uloc.user_cb = $session.user

  /* 2. Join with Patient Master for location logic */
  inner join ZHIMS_I_PATIENT_REG as pat_reg on  pat_reg.customerid = neon.patientid

                                            /* 3. Filter Logic */
                                            and (
                                               uloc.Location = pat_reg.zloc_detl -- Match Location
                                               or uloc.Location = ''             -- Blank sees ALL
                                            )

  composition [*] of zhims_i_zopd_neon_med as _med
{
  key neon.zuid            as Zuid,
  key neon.opd_bill        as Opdbill,
      neon.fetchm,
      neon.patientname     as Patientname,
      neon.payername       as Payername,
      neon.gender          as Gender,
      neon.age             as Age,
      neon.ageunit         as Ageunit,
      neon.patientid       as Patientid,
      neon.opddate         as Opddate,
      neon.doctorname      as Doctorname,
      neon.doctorid        as Doctorid,
      neon.imforment       as Imforment,
      neon.chiefcomp       as Chiefcomp,
      neon.histprill       as Histprill,
      neon.feedhist        as Feedhist,
      neon.immuhist        as Immuhist,
      neon.painscrn        as Painscrn,
      neon.painscore       as Painscore,
      neon.painmanage      as Painmanage,
      neon.pamedhist       as Pamedhist,
      neon.famiyhist       as Famiyhist,
      neon.socialhist      as Socialhist,
      neon.currmed         as Currmed,
      neon.phyhr           as Phyhr,
      neon.phybp           as Phybp,
      neon.phytemp         as Phytemp,
      neon.phyres          as Phyres,
      neon.phyleng         as Phyleng,
      neon.phyweight       as Phyweight,
      neon.phyhc           as Phyhc,
      neon.conpallor       as Conpallor,
      neon.conlcter        as Conlcter,
      neon.condysm         as Condysm,
      neon.connutri        as Connutri,
      neon.conabf          as Conabf,
      neon.eyeredness      as Eyeredness,
      neon.eyereflex       as Eyereflex,
      neon.eyepupi         as Eyepupi,
      neon.eyesqi          as Eyesqi,
      neon.eyeabf          as Eyeabf,
      neon.thronose        as Thronose,
      neon.throears        as Throears,
      neon.throorph        as Throorph,
      neon.throabf         as Throabf,
      neon.respeff         as Respeff,
      neon.respauscult     as Respauscult,
      neon.respoth         as Respoth,
      neon.respabf         as Respabf,
      neon.headcep         as Headcep,
      neon.headcran        as Headcran,
      neon.headsize        as Headsize,
      neon.headshape       as Headshape,
      neon.headfaci        as Headfaci,
      neon.headabf         as Headabf,
      neon.dysmminor       as Dysmminor,
      neon.dysmmajor       as Dysmmajor,
      neon.dysmabf         as Dysmabf,
      neon.gasabd          as Gasabd,
      neon.gashern         as Gashern,
      neon.gasliver        as Gasliver,
      neon.gasbowel        as Gasbowel,
      neon.gasabf          as Gasabf,
      neon.cardweight      as Cardweight,
      neon.cardbreath      as Cardbreath,
      neon.cardcyan        as Cardcyan,
      neon.cardpuls        as Cardpuls,
      neon.cardheart       as Cardheart,
      neon.cardmur         as Cardmur,
      neon.cardabf         as Cardabf,
      neon.neuant          as Neuant,
      neon.neutone         as Neutone,
      neon.neureflex       as Neureflex,
      neon.neuneuro        as Neuneuro,
      neon.neudev          as Neudev,
      neon.neuabf          as Neuabf,
      neon.psyappr         as Psyappr,
      neon.psyexc          as Psyexc,
      neon.psyint          as Psyint,
      neon.psyabf          as Psyabf,
      neon.skturg          as Skturg,
      neon.skrash          as Skrash,
      neon.skhem           as Skhem,
      neon.skneur          as Skneur,
      neon.skpigm          as Skpigm,
      neon.skoth           as Skoth,
      neon.skabf           as Skabf,
      neon.genmass         as Genmass,
      neon.gengenti        as Gengenti,
      neon.gentest         as Gentest,
      neon.genabf          as Genabf,
      neon.endmass         as Endmass,
      neon.endskin         as Endskin,
      neon.endcoar         as Endcoar,
      neon.endpen          as Endpen,
      neon.endabf          as Endabf,
      neon.others          as Others,
      neon.provdia         as Provdia,
      neon.invstpl         as Invstpl,
      neon.maintreat       as Maintreat,
      neon.hosreq          as Hosreq,
      neon.hosest          as Hosest,
      neon.investigation   as Investigation,
      neon.allergy         as Allergy,
      neon.remarks         as Remarks,
      neon.fdate           as Fdate,
      neon.zdate           as Zdate,
      neon.ztime           as Ztime,
      neon.attachment      as Attachment,
      neon.mimetype        as Mimetype,
      neon.filename        as Filename,
      @Semantics.user.createdBy: true
      neon.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      neon.zcreatedat       as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      neon.zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      neon.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      neon.zlastchanged    as Zlastchanged,
      _med
}
