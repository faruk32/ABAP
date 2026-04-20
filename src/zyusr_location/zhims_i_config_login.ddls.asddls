@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCONFIG_LOGIN'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZHIMS_I_CONFIG_LOGIN
  as select from zconfig_login
{
  key user_id         as UserID,
      name            as Name,
      location        as Location,
      username        as PMSUsername,
      password        as PMSPassword,
      pcsusername     as PCSUsername,
      pcspassword     as PCSPassword,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged
}
