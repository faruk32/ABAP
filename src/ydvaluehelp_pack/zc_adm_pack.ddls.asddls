@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for admission package'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_ADM_PACk
  provider contract transactional_query as projection on ZI_ADM_PACk
{
    key Admpack
}

