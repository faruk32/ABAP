@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Normal Emr Treatment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_EMR_NRL_TREAT
  as select from zemr_nrl_treat as emr
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = emr.patientid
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

  key emr.patientid       as Patientid,
  key emr.emrno           as Emrno,
      emr.patname         as Patname,
      emr.age             as Age,
      emr.ageunit         as Ageunit,
      emr.gender          as Gender,
      emr.rel             as Rel,
      emr.rel_phone       as RelPhone,
      emr.zadd            as Zadd,
      emr.zrel_add        as ZrelAdd,
      emr.zdate           as Zdate,
      emr.ztime           as Ztime,
      emr.attend_doc      as AttendDoc,
      emr.brought         as Brought,
      emr.adm_und1        as AdmUnd1,
      emr.adm_und2        as AdmUnd2,
      emr.adm_und3        as AdmUnd3,
      emr.adm_und4        as AdmUnd4,
      emr.category        as Category,
      emr.triage          as Triage,
      emr.htn             as Htn,
      emr.ihd             as Ihd,
      emr.dm              as Dm,
      emr.cva             as Cva,
      emr.airway          as Airway,
      emr.ztemp           as Ztemp,
      emr.zunit           as Zunit,
      emr.hr              as Hr,
      emr.rr              as Rr,
      emr.bp              as Bp,
      emr.spo2            as Spo2,
      emr.food_taken      as FoodTaken,
      emr.cvs             as Cvs,
      emr.pa              as Pa,
      emr.chest           as Chest,
      emr.gcs             as Gcs,
      emr.hother          as Hother,
      emr.allergy         as Allergy,
      emr.lmp             as Lmp,
      emr.pain_scr        as PainScr,
      emr.blood_agnt      as BloodAgnt,
      emr.cbg             as Cbg,
      emr.cns             as Cns,
      emr.others          as Others,
      emr.inst_name       as InstName,
      emr.pro_diag        as ProDiag,
      emr.advice          as Advice,
      emr.co              as Co,
      emr.ho              as Ho,
      emr.past_history    as PastHistory,
      emr.medication      as Medication,
      emr.attachment,
      emr.mimetype,
      emr.filename,
      @Semantics.user.createdBy: true
      emr.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      emr.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      emr.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      emr.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      emr.zlastchanged    as Zlastchanged
}
