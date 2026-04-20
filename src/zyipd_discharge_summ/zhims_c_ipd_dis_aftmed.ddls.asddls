@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View of  ZHIMS_I_IPD_DIS_AFTMED'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_DIS_AFTMED
  as projection on ZHIMS_I_IPD_DIS_AFTMED
{
  key patient_id,
  key adm_id,
  key discharge_id,
  key itemno,
      @UI.hidden: true
      zmatnr,
      @UI.hidden: true
      zmaktx,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_DIS_SUMM_DRUG', element: 'Productstatus'},
        additionalBinding: [
//                            { localElement: 'molecule' , element: 'Moleculedes' , usage: #FILTER_AND_RESULT },
                            { localElement: 'zmatnr' , element: 'Matnr' , usage: #RESULT },
                            { localElement: 'zmaktx' , element: 'Maktx' , usage: #RESULT }],
                            
       useForValidation: true, distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Drug Form'
      drug,
      molecule,
      dose,
      route,
      freq_time,
      zdate,
      ztime,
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
      _summ5 : redirected to parent ZHIMS_C_IPD_DISCH_SUMM
}
