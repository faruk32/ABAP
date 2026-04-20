@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Vh for Police Station'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_POLICE_STATION
  as select from ZI_CITY
{
      @UI.hidden: true
  key SlNo,
      @UI.hidden: true
      City,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Police Station'
      PoStation,
      @UI.hidden: true
      Pooffice,
      @UI.hidden: true
      State,
      @UI.hidden: true
      Contry,
      @UI.hidden: true
      Pincode
}
