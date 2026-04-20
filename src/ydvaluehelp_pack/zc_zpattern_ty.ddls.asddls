@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZPATTERN_TY'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_ZPATTERN_TY
  provider contract transactional_query as projection on ZI_ZPATTERN_TY
{
    key Pid,
    Pattern
}
