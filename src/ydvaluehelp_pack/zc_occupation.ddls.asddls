@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View For Occupatiobn'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_OCCUPATION
  provider contract transactional_query as projection on ZI_OCCUPATION
{
    key Occup
}
