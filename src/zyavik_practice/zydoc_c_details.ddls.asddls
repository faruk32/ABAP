@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Doctor''s Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZYDOC_C_DETAILS
  provider contract transactional_query
  as projection on ZYDOC_DETAILS
{
  key Id,
      Name,
      Department,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged
}
