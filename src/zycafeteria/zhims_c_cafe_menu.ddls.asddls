@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZCAFE_MENU'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZHIMS_C_CAFE_MENU
  provider contract TRANSACTIONAL_QUERY
  as projection on ZHIMS_I_CAFE_MENU
  association [1..1] to ZHIMS_I_CAFE_MENU as _BaseEntity on $projection.PRODUCTNAME = _BaseEntity.PRODUCTNAME
{
  key Productname,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency', 
      Entity.Name: 'I_CurrencyStdVH', 
      Useforvalidation: true
    } ]
  }
  CukyField,
  @Semantics: {
    Amount.Currencycode: 'CukyField'
  }
  Rate,
  @Semantics: {
    User.Createdby: true
  }
  Zcreatedby,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  Zcreatedat,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  Zchangedby,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  Zlcllastchanged,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  Zlastchanged,
  _BaseEntity
}
