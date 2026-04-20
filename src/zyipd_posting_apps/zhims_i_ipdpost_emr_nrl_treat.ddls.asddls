@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Normal Emr Treat Sheet'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPDPOST_EMR_NRL_TREAT
  as select from zemr_nrl_tre_sht    as emr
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
  association to parent ZHIMS_I_IPD_POBILL_HD_TREAT as _HDR on  $projection.patientid = _HDR.patient_id
                                                            and $projection.episodeid = _HDR.adm_id
{
  key emr.episodeid      ,
  key emr.patientid      ,
  key emr.refby          ,
  key emr.slno           ,
      emr.patname        ,
      emr.age            ,
      emr.ageunit        ,
      emr.gender         ,
      emr.bedno          ,
      emr.consdoc        ,
      emr.rmodoc         ,
      emr.zdate          ,
      emr.ztime          ,
      emr.pronote        ,
      emr.invsord        ,
      emr.attachment,
      emr.c_attachment,
      emr.mimetype,
      emr.filename,
      emr.c_filename,
      @Semantics.user.createdBy: true
      emr.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      emr.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      emr.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      emr.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      emr.zlastchanged    as Zlastchanged,
      _HDR
}
