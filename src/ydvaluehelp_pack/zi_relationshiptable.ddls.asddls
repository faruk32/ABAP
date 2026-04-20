@EndUserText.label: 'Relationship table'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZI_RelationshipTable
  as select from ZRELATSH
  association to parent ZI_RelationshipTable_S as _RelationshipTablAll on $projection.SingletonID = _RelationshipTablAll.SingletonID
{
  key ZRELATSH as Zrelatsh,
  @Consumption.hidden: true
  1 as SingletonID,
  _RelationshipTablAll
  
}
