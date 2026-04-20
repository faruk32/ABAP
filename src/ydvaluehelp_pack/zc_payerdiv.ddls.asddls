@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Payer Division Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_PAYERDIV
  provider contract transactional_query as projection on ZI_PAYERDIV
{
    key Division
}
