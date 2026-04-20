@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Service Type Value Help'
@ObjectModel.resultSet.sizeCategory: #XS  // <--- This makes it a Dropdown
@Metadata: {
    ignorePropagatedAnnotations: true
}
define view entity ZI_SERVICE_TYPE_VH
  as select from I_Language
{
//      @ObjectModel.text.element: ['Description']
  key cast( 'I' as abap.char(1) )                 as ServiceType,
      cast( 'Internal Service' as abap.char(20) ) as Description
}
where
  Language = $session.system_language
union all select from I_Language
{
//            @ObjectModel.text.element: ['Description']
  key cast( 'E' as abap.char(1) )                 as ServiceType,
      cast( 'External Service' as abap.char(20) ) as Description
}
where
  Language = $session.system_language
