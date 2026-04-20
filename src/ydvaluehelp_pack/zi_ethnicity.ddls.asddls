@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of zethnicity'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zi_ethnicity as select from zethnicity_ty
//composition of target_data_source_name as _association_name
{
    key zethnicity as Zethnicity
//    _association_name // Make association public
}
