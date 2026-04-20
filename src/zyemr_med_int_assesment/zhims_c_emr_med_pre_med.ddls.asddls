@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view forEmergency Medi PreMed'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_EMR_MED_PRE_MED
  as projection on ZHIMS_I_EMR_MED_PRE_MED
{
      @Search.defaultSearchElement: true
  key patient_id,
  key emrno,
  key itemno,
      @UI.hidden: true
      zmatnr,
      @UI.hidden: true
      zmaktx,
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_DIS_SUMM_DRUG', element: 'Productstatus'},
        additionalBinding: [
                            { localElement: 'zmatnr' , element: 'Matnr' , usage: #RESULT },
                            { localElement: 'zmaktx' , element: 'Maktx' , usage: #RESULT }],
                            
       useForValidation: true, distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Medication Name'
      drug,
      molecule,
      dose,
      route,
      @UI.multiLineText: true
      freq_time,
      durn,
      last_dose_d,
      last_dose_t,
      on_add,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOSE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ndose,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _premed : redirected to parent ZHIMS_C_EMR_MED_INT_AST
}
