@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Paitent Source Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_PAT_SRC provider contract transactional_query as projection on ZI_PAT_SRC
{
    key Zpatsrc
//    _association_name // Make association public
}
