@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Vh for Country'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_COUNTRY
  as select from ZVH_I_COUNTRY_NAME
{
  @UI.hidden: true
  key Slno,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Country'
      Country
      //    Zcreatedby,
      //    Zcreatedat,
      //    Zchngdby,
      //    Zlcllastchanged,
      //    Zlastchanged
}
