@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZADMITTED_IN'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_ADMITTED_IN as select from zadmitted_in
//composition of target_data_source_name as _association_name
{
    key admittedin as Admittedin
//    _association_name // Make association public
}
