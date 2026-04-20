@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help User'
@Search.searchable: true
define view entity ZVH_USER
  as select from I_BusinessUserBasic as _BUser
//  association [1..1] to ZC_Userlocation as _user on _user.UserId = _BUser.UserID
//  inner join ZC_Userlocation as _user on _user.user_cb = _BUser.UserID
{
      @ObjectModel.text.element: [ 'PersonFullName' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
  key _BUser.BusinessPartner,
      @UI.hidden: true
      _BUser.UserID,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _BUser.PersonFullName

}
