@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of Zethnicity'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zc_ethnicity
  provider contract transactional_query as projection on zi_ethnicity
{
    key Zethnicity
}
