@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View For Alloted Bed'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_ALLOTEDBED
  provider contract transactional_query as projection on ZI_ALLOTEDBED
{
    key Allocbed,
    cbed_type
}
