@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View IPD Discharge Summary'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_IPD_DISCH_SUMM
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_DISCH_SUMM
{

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'customerid' },
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_DISCH_SUMM', element: 'customerid' },
                                          additionalBinding: [
                                          { localElement: 'adm_id', element: 'AdmissionId', usage: #FILTER_AND_RESULT  },
      //                                          { localElement: 'discharge_id', element: 'Zdischargeid', usage: #FILTER_AND_RESULT  },
                                          { localElement: 'zpatientname', element: 'concatenated_name', usage: #RESULT }
      //                                          { localElement: 'ddate', element: 'Zeffectdt', usage: #RESULT  },
      //                                          { localElement: 'dtime', element: 'Zeffecttime', usage: #RESULT  }

                                          ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'UHID'
      @ObjectModel.text.element: [ 'zpatientname' ]
  key patient_id,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_EMR_PAITENT_ADM', element: 'AdmissionId'},
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_DISCH_SUMM', element: 'AdmissionId' },
      additionalBinding: [
      { localElement: 'patient_id', element: 'customerid', usage: #FILTER  },
      { localElement: 'zpatientname', element: 'concatenated_name', usage: #RESULT }
      //      { localElement: 'discharge_id', element: 'Zdischargeid', usage: #FILTER_AND_RESULT  },
      //      { localElement: 'ddate', element: 'Zeffectdt', usage: #RESULT  },
      //      { localElement: 'dtime', element: 'Zeffecttime', usage: #RESULT  }
      ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key adm_id,
      //      @Consumption.valueHelpDefinition: [{ entity:{ name: 'YVH_DISCH_PATID', element: 'Zdischargeid'},
      //      additionalBinding: [
      //      { localElement: 'patient_id', element: 'Zpatientid', usage: #FILTER  }
      //      { localElement: 'zpatientname', element: 'concatenated_name', usage: #RESULT }
      //      { localElement: 'adm_id', element: 'Zadmissionid', usage: #FILTER_AND_RESULT  },
      //      { localElement: 'ddate', element: 'Zeffectdt', usage: #RESULT  },
      //      { localElement: 'dtime', element: 'Zeffecttime', usage: #RESULT  }

      //      ], useForValidation: true, distinctValues: true}]
      @EndUserText.label: 'Discharge Id'
      @UI.hidden: true
  key discharge_id,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Patient Name'
      zpatientname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      ddate,
      dtime,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRINT_SUMM', element: 'text'},
      distinctValues: true
         }]
      pcss,
      diag,
      clinical_smry,
      cond_pat,
      rest,
      diet,
      fluid_intake,
      other_avc,
      review,
      attach,
      sugg_plan,
      ot_note,
      reaofadm,
      proce,
      therape,
      angio,
      med_pat_copd,
      card_surg,
      ortho,
      surg_append,
      newborn,
      peadiatric,
      gynea,
      onco,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'ZVH_APPROVED', element: 'text'},
       distinctValues: true
          }]
      appvd,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

      contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      createdby,
      changedby,
      /* Associations */
      _icu    : redirected to composition child ZHIMS_C_IPD_MNG_ICU,
      _med    : redirected to composition child ZHIMS_C_IPD_DISCH_MED,
      _refdoc : redirected to composition child ZHIMS_C_IPD_REF_DOC,
      _unddoc : redirected to composition child ZHIMS_C_IPD_UND_DOC,
      _aftmed : redirected to composition child ZHIMS_C_IPD_DIS_AFTMED
}
