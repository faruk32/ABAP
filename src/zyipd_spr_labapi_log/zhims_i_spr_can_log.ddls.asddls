@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for SPR CANCEL Log'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_SPR_CAN_LOG
  as select from zspr_can_api_log
  association to parent zhims_i_zipd_spr as _parent on  $projection.AdmId     = _parent.AdmId
                                                    and $projection.Sprno     = _parent.Sprno
                                                    and $projection.Patientid = _parent.Patientid
                                                    and $projection.Zdate     = _parent.Zdate
{
  key logid           as Logid,
  key status          as Status,
  key adm_id          as AdmId,
  key patientid       as Patientid,
  key sprno           as Sprno,
  key zdate           as Zdate,
      ztime           as Ztime,
      url             as Url,
      json            as Json,
      flag            as Flag,
      system_date     as SystemDate,
      system_time     as SystemTime,
      statuscode      as Statuscode,
      responsetext    as Responsetext,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchngdby        as Zchngdby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _parent
}
