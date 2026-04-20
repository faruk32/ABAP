@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Consumption View of BED OCCUPANCY'
@ObjectModel.modelingPattern: #ANALYTICAL_QUERY
@ObjectModel.supportedCapabilities: [#ANALYTICAL_QUERY]
@Metadata.allowExtensions: true
define transient view entity ZYIPD_CON_BED_OCCUPANCY
  provider contract analytical_query
  with parameters
    @EndUserText.label: 'Location'
    p_location : abap.char(10),
    @EndUserText.label: 'Date'
    p_date     : abap.dats,
    @EndUserText.label: 'Time'
    p_time     : abap.tims
  //
  as projection on ZYIPD_C_BED_OCCUPANCY
                   ( p_date : $parameters.p_date ,
                   p_time : $parameters.p_time,
                   p_location : $parameters.p_location )
{
  Bedid,
  Locations,
  //    Fromdt,
  //    Todt,
  EffTime,
  BedStatus,
  OccupiedFlag

}
