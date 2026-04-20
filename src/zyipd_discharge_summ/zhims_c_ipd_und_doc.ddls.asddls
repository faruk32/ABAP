@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for IPD Under Doctor'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_UND_DOC
  as projection on ZHIMS_i_IPD_UND_DOC
{
      @Search.defaultSearchElement: true
  key patient_id,
  key adm_id,
  key discharge_id,
  key itemno,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_HOSPITAL_DOC', entity.element: 'DoctorId',
      @Consumption.valueHelpDefinition: [{ entity.name: 'Zvh_doctors', entity.element: 'DoctorId',
      additionalBinding: [{ localElement: 'doc_name' , element: 'DoctorName', usage: #RESULT },
                          { localElement: 'dspln' , element: 'DoctorType', usage: #RESULT } ]
                          ,useForValidation: true, distinctValues: true } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Doctor Id'
      doc_id,
      doc_name,
      dspln,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ROLE_PLAY', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      role_play,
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
      /* Associations */
      _summ : redirected to parent ZHIMS_C_IPD_DISCH_SUMM
}
