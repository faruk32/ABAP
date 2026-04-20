@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Card Assign projection view'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.resultSet.sizeCategory: #XS
define root view entity ZC_card_assign
  provider contract transactional_query
  as projection on zi_card_assign
{
@UI.hidden: true
  key sl_no,
      card_type
}
