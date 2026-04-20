@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Search Help for Cafeteria Menu'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_CAFETERIA_MENU
  as select from ZHIMS_I_CAFE_MENU
{
  key Productname,
      @UI.hidden: true
      CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      Rate

}
