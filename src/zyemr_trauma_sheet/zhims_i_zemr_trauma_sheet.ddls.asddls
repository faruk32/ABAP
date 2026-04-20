@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZEMR_TRAUMA_SHEET'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZEMR_TRAUMA_SHEET
  as select from zemr_trauma_sht as truma
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = truma.patientid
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
{
  key truma.patientid       as Patientid,
  key truma.emrno           as Emrno,
      truma.admid           as Admid,
      truma.zfname          as Zfname,
      truma.zmname          as Zmname,
      truma.zlname          as Zlname,
      truma.age             as Age,
      truma.gender          as Gender,
      truma.bedno           as Bedno,
      truma.admdoc          as Admdoc,
      truma.admdate         as Admdate,
      truma.admtime         as Admtime,
      truma.priority        as Priority,
      truma.methodarriv     as Methodarriv,
      truma.mechinjury      as Mechinjury,
      truma.allgdate        as Allgdate,
      truma.allgtime        as Allgtime,
      truma.plcincident     as Plcincident,
      truma.detmechinjury   as Detmechinjury,
      truma.othertreat      as Othertreat,
      truma.allergies       as Allergies,
      truma.lmp             as Lmp,
      truma.lastmeal        as Lastmeal,
      truma.lasttetanus     as Lasttetanus,
      truma.pastmedhis      as Pastmedhis,
      truma.medications     as Medications,
      truma.pulse           as Pulse,
      truma.zbp             as Zbp,
      truma.o2satra         as O2satra,
      truma.cbglucose       as Cbglucose,
      truma.ztemp           as Ztemp,
      truma.painscore       as Painscore,
      truma.heartsound      as Heartsound,
      truma.pls_r_carcodit  as PlsRCarcodit,
      truma.pls_l_carcodit  as PlsLCarcodit,
      truma.pls_r_radial    as PlsRRadial,
      truma.pls_l_radial    as PlsLRadial,
      truma.pls_r_femoral   as PlsRFemoral,
      truma.pls_l_femoral   as PlsLFemoral,
      truma.pls_r_bracial   as PlsRBracial,
      truma.pls_l_bracial   as PlsLBracial,
      truma.pls_r_foot      as PlsRFoot,
      truma.pls_l_foot      as PlsLFoot,
      truma.pls_r_pupils    as PlsRPupils,
      truma.pls_l_pupils    as PlsLPupils,
      truma.airpatent       as Airpatent,
      truma.airprob         as Airprob,
      truma.artiair         as Artiair,
      truma.spinecola       as Spinecola,
      truma.consalert       as Consalert,
      truma.consverbal      as Consverbal,
      truma.conspain        as Conspain,
      truma.consunrespons   as Consunrespons,
      truma.geye            as Geye,
      truma.gbstverbal      as Gbstverbal,
      truma.gbstmotorrspn   as Gbstmotorrspn,
      truma.caprefill       as Caprefill,
      truma.breathing       as Breathing,
      truma.extinjury       as Extinjury,
      truma.logroll         as Logroll,
      truma.bld_cbc         as BldCbc,
      truma.bld_urea        as BldUrea,
      truma.bld_cretin      as BldCretin,
      truma.bld_abg         as BldAbg,
      truma.bld_sopo        as BldSopo,
      truma.bld_grp         as BldGrp,
      truma.bld_clot        as BldClot,
      truma.bld_amy         as BldAmy,
      truma.xray_chestap    as XrayChestap,
      truma.xray_cspineap   as XrayCspineap,
      truma.xray_pelvisap   as XrayPelvisap,
      truma.prov_diagon     as ProvDiagon,
      truma.other_inv       as OtherInv,
      truma.iv_cannula      as IvCannula,
      truma.foley_cathe     as FoleyCathe,
      truma.cv_line         as CvLine,
      truma.chest_drain     as ChestDrain,
      truma.et_intrubation  as EtIntrubation,
      truma.ng_tube         as NgTube,
      truma.nedle_deco      as NedleDeco,
      truma.plaster         as Plaster,
      truma.thoracotomy     as Thoracotomy,
      truma.cpr             as Cpr,
      truma.mlc             as Mlc,
      truma.name1           as Name1,
      truma.name2           as Name2,
      truma.name3           as Name3,
      truma.name4           as Name4,
      truma.name5           as Name5,
      truma.name6           as Name6,
      truma.disposal        as Disposal,
      truma.dis1            as Dis1,
      truma.dis2            as Dis2,
      truma.dis3            as Dis3,
      truma.dis4            as Dis4,
      truma.member1         as Member1,
      truma.member2         as Member2,
      truma.member3         as Member3,
      truma.member1time     as Member1time,
      truma.member2time     as Member2time,
      truma.member3time     as Member3time,
      truma.secondery_surv  as SeconderySurv,
      truma.attachment,
      truma.mimetype,
      truma.filename,
      @Semantics.user.createdBy: true
      truma.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      truma.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      truma.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      truma.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      truma.zlastchanged    as Zlastchanged
      //    _association_name // Make association public
}
