@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZVH_I_COUNTRY_NAME'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZVH_C_COUNTRY_NAME
  provider contract transactional_query
  as projection on ZVH_I_COUNTRY_NAME
{
  key Slno,
      Country,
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
}
