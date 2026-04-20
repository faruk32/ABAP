@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for communication arrangments'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zi_user_com_arr
  as select from zuser_com_arr
  //composition of target_data_source_name as _association_name
{
  key slno,
      commuser,
      password,
      comm_scenario,
      service_id,
      zurl,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged
      //    _association_name // Make association public
}
