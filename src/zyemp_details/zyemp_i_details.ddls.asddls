@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS For employee table'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZYEMP_I_DETAILS
  as select from zemp_table

{
  key emp_id           as EmpId,
      emp_name         as EmpName,
      emp_dep          as EmpDep,
      emp_salary       as EmpSalary,
      emp_joining_date as EmpJoiningDate,
      emp_contact      as EmpContact,
      emp_gender       as EmpGender,
      company_name     as CompanyName,
      company_address  as CompanyAddress,
      company_email    as CompanyEmail

}
