@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for scheme rate type'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SCH_RATE_TYPE as select from zsch_rate_type
//composition of target_data_source_name as _association_name
{
    key schemerttyp as Schemerttyp
//    _association_name // Make association public
}
