@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For Bed Assign'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_BEDASSIGN
  as select from zbedassign_ty
  //composition of target_data_source_name as _association_name
{
  key bed_id       as BedId,
  key bed_type     as BedType,
      //  key bed_asgn as BedAsgn,
      availability as Availability
      

      //    _association_name // Make association public
}
where availability = 'Y'
