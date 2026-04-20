@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Counsellor Type Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_COUNSELLOR_TY provider contract transactional_query as projection on ZI_COUNSELLOR_TY
{
    key Cnslrty
//    _association_name // Make association public
}
