@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZSPR_API_LOG000'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZIPD_I_SPR_API_LOG
  as select from zspr_api_log as SPR_API
{
  key adm_id          as AdmID,
  key patientid       as Patientid,
  key sprno           as Sprno,
  key zdate           as Zdate,
      ztime           as Ztime,
      url             as Url,
      json            as Json,
      flag            as Flag,
      system_date     as SystemDate,
      system_time     as SystemTime,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged
}
