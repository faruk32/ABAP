@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For Diet Assign'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_DIETASSIGN as select from zdietassign_ty
//composition of target_data_source_name as _association_name
{
    key diet_asgd as DietAsgd
//    _association_name // Make association public
}
