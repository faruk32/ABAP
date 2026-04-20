@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for OPD Doctor Scheduling item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_OPD_DOC_SCH_ITEM as projection on ZHIMS_I_OPD_DOC_SCH_ITEM
{
    key Dept,
    key Docname,
    key Slno,
    key Selectday,
    key Location,
//    @UI.hidden: true
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_OPD_ROOM', element: 'value_low'},
      distinctValues: true
         }]
    Room,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_OPD_CHAMBER', element: 'value_low'},
      distinctValues: true
         }]
    Chamber,
//    @Consumption.valueHelpDefinition: [{ entity:{
//      name: 'ZVH_SELECT_DAY', element: 'value_low'},
//      distinctValues: true
//         }]
  
    @UI.hidden: true
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_DOC_SHIFT', element: 'value_low'},
      distinctValues: true
         }]
    Shift,
    Ftime,
    Totime,
    Intervals,
    Nopat,
    Availability,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _parent: redirected to parent ZHIMS_C_OPD_DOC_SCH_HD
}
