@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help For Surgical Patient'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
define view entity ZVH_SPATIENT as select from zpatient_reg
{
    @EndUserText.label: 'Patient Id'
  key zpatient_id   as zpatient_id,
    @EndUserText.label: 'First Name'
  zfname as zfname,
    @EndUserText.label: 'Middle Name'
  zmname as zmname,
    @EndUserText.label: 'Last Name'
  zlname  as zlname
}
