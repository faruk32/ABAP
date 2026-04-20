@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Discharge Ward'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_IPD_DISWARD
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_DISWARD

{

      @EndUserText.label: 'Patient Id'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_DISCH_PATID', element: 'Zpatientid' },
      additionalBinding: [
                          { localElement: 'Admissionid', element: 'Zadmissionid', usage: #FILTER_AND_RESULT },
                          { localElement: 'Dischargeid', element: 'Zdischargeid', usage: #FILTER_AND_RESULT },
                          { localElement: 'Patientname', element: 'Zpatientname', usage: #RESULT }

                                          ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.text.element: [ 'Patientname' ]
  key Patientid,
      //      @Consumption.valueHelpDefinition: [{ entity:{
      //      name: 'ZVH_PATIENT_ADM_BILL', element: 'AdmissionId'},
      //      additionalBinding: [
      //      { localElement: 'Patientid', element: 'customerid', usage: #FILTER_AND_RESULT  },
      //      { localElement: 'Dischargeid', element: 'DischargeId', usage: #FILTER_AND_RESULT  },
      //      { localElement: 'Patientname', element: 'concatenated_name', usage: #FILTER_AND_RESULT  }
      //      ],
      //      distinctValues: true }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_DISCH_PATID', element: 'Zadmissionid' },
          additionalBinding: [
                              { localElement: 'Patientid', element: 'Zpatientid', usage: #FILTER },
                              { localElement: 'Dischargeid', element: 'Zdischargeid', usage: #FILTER },
                              { localElement: 'Patientname', element: 'Zpatientname', usage: #RESULT }

                                              ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Admissionid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key Diswardid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_DISCH_PATID', element: 'Zdischargeid' },
          additionalBinding: [
                              { localElement: 'Patientid', element: 'Zpatientid', usage: #FILTER },
                              { localElement: 'Admissionid', element: 'Zadmissionid', usage: #FILTER },
                              { localElement: 'Patientname', element: 'Zpatientname', usage: #RESULT }

                                              ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Dischargeid,
      //      @Search.defaultSearchElement: true
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Patientname,
      Zdate,
      Ztime,
      Bedflag,
      Actdisward,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged

}
