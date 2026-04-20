@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZSPR_API_LOG000'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZIPD_C_SPR_API_LOG
  provider contract transactional_query
  as projection on ZIPD_I_SPR_API_LOG
  association [1..1] to ZIPD_I_SPR_API_LOG as _BaseEntity on  $projection.AdmID     = _BaseEntity.AdmID
                                                          and $projection.Patientid = _BaseEntity.Patientid
                                                          and $projection.Sprno     = _BaseEntity.Sprno
                                                          and $projection.Zdate     = _BaseEntity.Zdate
{
  key AdmID,
  key Patientid,
  key Sprno,
  key Zdate,
      Ztime,
      Url,
      Json,
      Flag,
      SystemDate,
      SystemTime,
      @Semantics: {
        user.createdBy: true
      }
      Zcreatedby,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      Zcreatedat,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Zchngdby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Zlcllastchanged,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Zlastchanged,
      _BaseEntity
}
