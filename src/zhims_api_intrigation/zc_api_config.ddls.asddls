@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZAPI_CONFIG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_API_CONFIG
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_API_CONFIG
  association [1..1] to ZR_API_CONFIG as _BaseEntity on $projection.NAME = _BaseEntity.NAME
{
  key Name,
  Value,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  Locallastchanged,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  Lastchanged,
  @Semantics: {
    User.Createdby: true
  }
  Createdby,
  @Semantics: {
    User.Lastchangedby: true
  }
  Changedby,
  _BaseEntity
}
