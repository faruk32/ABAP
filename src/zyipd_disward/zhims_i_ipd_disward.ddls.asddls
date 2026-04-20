@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD Discharge Ward'
define root view entity ZHIMS_I_IPD_DISWARD
  as select from zipd_disward        as disward
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = disward.patientid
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

  //composition of target_data_source_name as _association_name
{
  key disward.patientid       as Patientid,
  key disward.admissionid     as Admissionid,
  key disward.diswardid       as Diswardid,
      disward.dischargeid     as Dischargeid,
      disward.patientname     as Patientname,
      disward.zdate           as Zdate,
      disward.ztime           as Ztime,
      disward.actdisward      as Actdisward,
      disward.bedflag         as Bedflag,
      @Semantics.user.createdBy: true
      disward.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      disward.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      disward.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      disward.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      disward.zlastchanged    as Zlastchanged
      //    _association_name // Make association public
}
