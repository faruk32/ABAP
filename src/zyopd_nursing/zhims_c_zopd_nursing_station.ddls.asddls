@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for OPD Nursing Station'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZOPD_NURSING_STATION
  provider contract transactional_query as projection on ZHIMS_I_ZOPD_NURSING_STATION
{
  @Search.defaultSearchElement: true
   @Search.fuzzinessThreshold: 0.7                                                                         
   @Search.ranking: #HIGH
   @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
   additionalBinding: [{ localElement: 'Patientid', element: 'PATIENTID' , usage: #RESULT },
                       { localElement: 'Patientname', element: 'PATIENTNAME' , usage: #RESULT },
                       { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                       { localElement: 'Opddate', element: 'OPDDATE' , usage: #RESULT },
                       { localElement: 'Doctorname', element: 'DOCTORNAME' , usage: #RESULT }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key Opdbill,
    Patientname,
    Gender,
    Patientid,
    Opddate,
    Doctorname,
    doctorid,
    Bodytemp,
    Bodypres,
    Resprate,
    Height,
    Weight,
    Spo2,
    Pulse,
    Capbldgluco,
    Bmi,
    Headcircum,
    Bodysur,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true
      }]
    Painscore,
    @UI.multiLineText: true
    Emrnote,
    @Semantics.user.createdBy: true
    Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    Zcreatedat,
    @Semantics.user.lastChangedBy: true
    Zchngdby,
    @Semantics.user.localInstanceLastChangedBy: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged
}
