@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for Discharge CTVS'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_DISCH_CTVS
  provider contract transactional_query
  as projection on ZHIMS_I_DISCH_CTVS
{
      //      @Search.defaultSearchElement: true
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_DISCH_PATID', element: 'Zpatientid' },
      //      additionalBinding: [
      //                          { localElement: 'adm_id', element: 'Zadmissionid', usage: #FILTER_AND_RESULT },
      //                          { localElement: 'discharge_id', element: 'Zdischargeid', usage: #FILTER_AND_RESULT }
      //
      //                                          ], useForValidation: true, distinctValues: true}]

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'customerid' },
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_DISCH_SUMM', element: 'customerid' },
                                          additionalBinding: [
                                          { localElement: 'adm_id', element: 'AdmissionId', usage: #FILTER_AND_RESULT  },
                                          { localElement: 'zpatientname', element: 'concatenated_name', usage: #RESULT }
      //                                          { localElement: 'discharge_id', element: 'Zdischargeid', usage: #FILTER_AND_RESULT  },
      //                                          { localElement: 'zpatientname', element: 'concatenated_name', usage: #RESULT }

                                          ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'UHID'
      @ObjectModel.text.element: [ 'zpatientname' ]
  key paitentid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_EMR_PAITENT_ADM', element: 'AdmissionId'},
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_DISCH_SUMM', element: 'AdmissionId' },
      additionalBinding: [
      { localElement: 'paitentid', element: 'customerid', usage: #FILTER  },
        { localElement: 'zpatientname', element: 'concatenated_name', usage: #RESULT }
      //      { localElement: 'discharge_id', element: 'Zdischargeid', usage: #FILTER_AND_RESULT  },
      //      { localElement: 'ddate', element: 'Zeffectdt', usage: #RESULT  },
      //      { localElement: 'dtime', element: 'Zeffecttime', usage: #RESULT  }
      ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

  key adm_id,
      @EndUserText.label: 'Discharge Id'
      @UI.hidden: true
  key discharge_id,
      @EndUserText.label: 'Patient Name'
      zpatientname,
      ddate,
      dtime,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_SUMM_TY', element: 'value_low'},
      distinctValues: true, useForValidation: true }]
      dsumm_ty,
      @UI.multiLineText: true
      dsummary,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

       contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _child : redirected to composition child ZHIMS_C_DISCH_CTVSTY_ITEM
}
