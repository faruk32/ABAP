@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Payer table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.resultSet.sizeCategory: #XS

define root view entity ZC_PAYER
  provider contract transactional_query
  as projection on ZI_PAYER
{
  @UI.hidden: true
  key payer,
  key offcode,
      plant,
      area,
      desig,
      yadd,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged
}
