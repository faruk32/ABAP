//@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for OPD Doc Sche item Dash'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_OPD_DOC_SCH_ITEM_DASH
  as select from zopd_doc_sche_i as header
  //  ***********
    inner join   ZC_Userlocation as uloc on uloc.user_cb          = $session.user
                                         and(
                                           (
                                             uloc.Location        = header.location
                                           )
                                           or

                                           (
                                             uloc.Location        = ''
                                             and(
                                               header.location    = ''
                                               or header.location = 'KOLKATA'
                                               or header.location = 'SILIGURI'
                                             )
                                           )

                                           or

                                           (
                                             uloc.Location        = 'KOLKATA'
                                             and(
                                               header.location    = ''
                                               or header.location = 'KOLKATA'
                                             )
                                           )

                                         )
  //  ***********
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_SPECIALIZATIONTEXT', element: 'Type' } }]
      @Consumption.filter: {  multipleSelections: true, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #MEDIUM
  key header.dept            as Dept,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_specialization_doctor', element: 'DoctorName' },
       additionalBinding: [
       {localElement: 'Dept', element: 'Type', usage: #FILTER}]
       }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #MEDIUM
  key header.docname         as Docname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #MEDIUM
  key header.slno            as Slno,
  key header.location        as Location,
  key header.selectday       as Selectday,
      header.room            as Room,
      header.chamber         as Chamber,
      header.shift           as Shift,
      header.ftime           as Ftime,
      header.totime          as Totime,
      header.intervals       as Intervals,
      header.nopat           as Nopat,
      header.availability    as Availability,
      header.zcreatedby      as Zcreatedby,
      header.zcreatedat      as Zcreatedat,
      header.zchngdby        as Zchngdby,
      header.zlcllastchanged as Zlcllastchanged,
      header.zlastchanged    as Zlastchanged
}
