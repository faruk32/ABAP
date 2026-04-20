@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for scheme rate type'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_SCH_RATE_TYPE
  provider contract transactional_query as projection on ZI_SCH_RATE_TYPE
{
    key Schemerttyp
}
