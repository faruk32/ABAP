@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for city'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_CITY
  provider contract transactional_query
  as projection on ZI_CITY
{
  key SlNo,
      City,
      PoStation,
      Pooffice,
      State,
      Contry,
      Pincode,
//      @Semantics.user.createdBy: true
      Zcreatedby,
//      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
//      @Semantics.user.lastChangedBy: true
      Zchngdby,
//      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
//      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged
      //    _association_name // Make association public
}
