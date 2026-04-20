@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Nursing Station'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZOPD_NURSING_STATION
  as select from zopd_nurse_presc    as nurse
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = nurse.patientid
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
  key nurse.opdbill         as Opdbill,
      nurse.patientname     as Patientname,
      nurse.gender          as Gender,
      nurse.patientid       as Patientid,
      nurse.opddate         as Opddate,
      nurse.doctorname      as Doctorname,
      nurse.doctorid,
      nurse.bodytemp        as Bodytemp,
      nurse.bodypres        as Bodypres,
      nurse.resprate        as Resprate,
      nurse.height          as Height,
      nurse.weight          as Weight,
      nurse.spo2            as Spo2,
      nurse.pulse           as Pulse,
      nurse.capbldgluco     as Capbldgluco,
      nurse.bmi             as Bmi,
      nurse.headcircum      as Headcircum,
      nurse.bodysur         as Bodysur,
      nurse.painscore       as Painscore,
      nurse.emrnote         as Emrnote,
      @Semantics.user.createdBy: true
      nurse.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      nurse.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      nurse.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      nurse.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      nurse.zlastchanged    as Zlastchanged
      //    _association_name // Make association public
}
