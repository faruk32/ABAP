@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for admission package'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_ADM_PACk as select from zadm_pack_ty
//composition of target_data_source_name as _association_name
{
    key admpack as Admpack
//    _association_name // Make association public
}

