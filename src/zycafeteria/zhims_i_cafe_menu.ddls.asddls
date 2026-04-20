@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCAFE_MENU'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZHIMS_I_CAFE_MENU
  as select from ZCAFE_MENU
{
  key productname as Productname,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_CurrencyStdVH', 
    entity.element: 'Currency', 
    useForValidation: true
  } ]
  cuky_field as CukyField,
  @Semantics.amount.currencyCode: 'CukyField'
  rate as Rate,
  @Semantics.user.createdBy: true
  zcreatedby as Zcreatedby,
  @Semantics.systemDateTime.createdAt: true
  zcreatedat as Zcreatedat,
  @Semantics.user.localInstanceLastChangedBy: true
  zchangedby as Zchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  zlcllastchanged as Zlcllastchanged,
  @Semantics.systemDateTime.lastChangedAt: true
  zlastchanged as Zlastchanged
}
