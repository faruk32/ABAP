@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view : IPD Sarvice Package Request'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zhims_i_zipd_spr

  as select from zipd_spr            as spr
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb = $session.user
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid     = spr.patientid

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
//  association to ZHIMS_I_CONFIG_LOGIN       as exturl on exturl.UserID = $session.user
  composition [*] of zhims_i_zipd_spr_item  as _child
  composition [0..*] of ZHIMS_I_SPR_LAB_LOG as _log
  composition [*] of ZHIMS_I_SPR_CAN_LOG    as _canlog
{
  key spr.adm_id          as AdmId,
  key spr.patientid       as Patientid,
  key spr.sprno           as Sprno,
      //      @Semantics.dateTime: true
  key spr.zdate           as Zdate,
      spr.payerdes        as Payerdes,
      spr.payer           as Payer,
      spr.payeruhid       as Payeruhid,
      spr.manualrefno     as Manualrefno,
      spr.name,
      spr.ztime           as Ztime,
      //@Semantics.dateTime: true
      spr.zsystdate       as Zsystdate,
      //  @Semantics.dateTime: true
      spr.zsysttime       as Zsysttime,
      spr.refby           as Refby,
      spr.prepareby       as Prepareby,
      spr.attachment,
      spr.mimetype,
      spr.filename,
      spr.clinicalhist,
      spr.boolean,
      @Semantics.user.createdBy: true
      spr.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      spr.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      spr.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      spr.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt:  true
      spr.zlastchanged    as Zlastchanged,

//      exturl.Username     as ExternalUser,
//      exturl.Password     as ExternalPass,
      _child,
      _log,
      _canlog

      //_association_name // Make association public
}
