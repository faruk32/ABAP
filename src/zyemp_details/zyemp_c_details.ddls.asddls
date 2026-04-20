@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection for employee table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZYEMP_C_DETAILS
  provider contract transactional_query
  as projection on ZYEMP_I_DETAILS
{
  key EmpId,
      EmpName,
      EmpDep,
      EmpSalary,
      EmpJoiningDate,
      EmpContact,
      EmpGender,
      CompanyName,
      CompanyAddress,
      CompanyEmail
}
