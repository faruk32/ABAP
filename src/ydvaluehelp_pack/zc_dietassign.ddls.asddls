@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View For Diet Assign'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_DIETASSIGN
  provider contract transactional_query as projection on ZI_DIETASSIGN
{
    key DietAsgd
}
