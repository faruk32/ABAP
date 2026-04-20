@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Insurance Company Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_INS_COM provider contract transactional_query as projection on ZI_INS_COM
{
    key Inscom
//    _association_name // Make association public
}
