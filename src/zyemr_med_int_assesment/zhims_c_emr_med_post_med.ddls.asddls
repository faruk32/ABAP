@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for Emr Med Post Medic'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_EMR_MED_POST_MED
  as projection on ZHIMS_I_EMR_MED_POST_MED
{
      @Search.defaultSearchElement: true
  key patient_id,
  key emrno,
  key itemno,
      
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_DIS_SUMM_DRUG', element: 'Productstatus'},
          additionalBinding: [
      //             { localElement: 'molecule' , element: 'Moleculedes' , usage: #FILTER_AND_RESULT },
                     { localElement: 'zmatnr' , element: 'Matnr' , usage: #RESULT },
                     { localElement: 'zmaktx' , element: 'Maktx' , usage: #RESULT }],

      useForValidation: true, distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Medication Name'
      drug,
      @UI.hidden: true
      zmatnr,
      @UI.hidden: true
      zmaktx,
      molecule,
      dose,
      route,
      freq_time,
      zdate,
      ztime,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      doctor_name,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _postmed : redirected to parent ZHIMS_C_EMR_MED_INT_AST
}
