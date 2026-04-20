@Analytics.dataCategory: #CUBE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Composite View for Bed Occupancy'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZYIPD_C_BED_OCCUPANCY
  with parameters
    p_location : abap.char(10),
    p_date     : abap.dats,
    p_time     : abap.tims
  as select from    ZYIPD_I_BED_OCCUPANCY      as Bed
    left outer join ZYIPD_I_BED_OCCUPANCY_ITEM as Alloc on  Bed.Bedid     = Alloc.Presentbedid
                                                        and Alloc.Fromdt  <= $parameters.p_date
                                                        and Alloc.Todt    >= $parameters.p_date
                                                        and Alloc.EffTime >= $parameters.p_time
{
  key Bed.Bedid,
      Bed.Locations,
      Alloc.Fromdt,
      Alloc.Todt,
      Alloc.EffTime,
      case
        when Alloc.Presentbedid is not null
          then 'OCCUPIED'
        else 'AVAILABLE'
      end as BedStatus,
      case
      when Alloc.Presentbedid is not null
      then 3
      else 1
      end as OccupiedFlag

}
where
  Bed.Locations = $parameters.p_location
