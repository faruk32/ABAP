@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Doctor Names from ZIPD_ADM'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZVH_DOCTOR_NAMES as select from zipd_adm
{
     key adm_under as Doctor
}
union
select from zipd_adm {
key adm_under2 as Doctor
}
union
select from zipd_adm {
key adm_under3 as Doctor
}
