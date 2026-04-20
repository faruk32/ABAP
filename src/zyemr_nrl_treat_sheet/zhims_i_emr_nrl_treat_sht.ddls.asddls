@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Normal Emr Treat Sheet'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_EMR_NRL_TREAT_SHT
  as select from zemr_nrl_tre_sht    as emr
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
  association to ZHIMS_I_CONFIG_LOGIN as exturl on exturl.UserID = $session.user
{

  key emr.episodeid           as Episodeid,
  key emr.patientid           as Patientid,
  key emr.refby               as Refby,
  key emr.slno                as Slno,
      emr.patname             as Patname,
      emr.age                 as Age,
      emr.ageunit             as Ageunit,
      emr.gender              as Gender,
      emr.bedno               as Bedno,
      emr.consdoc             as Consdoc,
      emr.rmodoc              as Rmodoc,
      emr.zdate               as Zdate,
      emr.ztime               as Ztime,
      emr.pronote             as Pronote,
      emr.invsord             as Invsord,
      emr.attachment,
      emr.c_attachment,
      emr.mimetype,
      emr.filename,
      emr.c_filename,
      @Semantics.user.createdBy: true
      emr.zcreatedby          as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      emr.zcreatedat          as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      emr.zchngdby            as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      emr.zlcllastchanged     as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      emr.zlastchanged        as Zlastchanged,
      // For External URL Access
      right(emr.episodeid, 7) as EpisodeNumber,
      exturl.PMSUsername         as PMSExternalUser,
      exturl.PMSPassword         as PMSExternalPass,
      exturl.PCSUsername         as PCSExternalUser,
      exturl.PCSPassword         as PCSExternalPass
}
