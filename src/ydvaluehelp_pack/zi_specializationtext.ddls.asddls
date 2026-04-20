@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BASIC VIEW SPECIALIZATIONTEXT'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SPECIALIZATIONTEXT
  as select from ztb039
  //association [*] to ZVH_SPECIALIZ_DOC as _type on $projection.Type = _type.DoctorType
  //composition of target_data_source_name as _association_name
{
  key type        as Type,
  key description as Description,
  materialno
      //    _type.DoctorName as DoctorName,
      //    _type
      //    _association_name // Make association public
}
