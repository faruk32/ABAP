@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For Occupatiobn'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_OCCUPATION as select from zoccupation_ty
//composition of target_data_source_name as _association_name
{
    key occup as Occup
//    _association_name // Make association public
}
