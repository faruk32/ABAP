@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Bed Occupancy'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZYIPD_I_BED_OCCUPANCY
  as select from zbed_master_dtld
{
  key bedid    as Bedid,
      location as Locations
}
