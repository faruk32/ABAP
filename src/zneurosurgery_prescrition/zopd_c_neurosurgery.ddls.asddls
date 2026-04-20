@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Neurosurgery'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZOPD_C_NEUROSURGERY
  provider contract transactional_query
  as projection on ZOPD_I_NEUROSURGERY
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
  key zuid,
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
      additionalBinding: [{ localElement: 'patientid', element: 'PATIENTID' , usage: #RESULT },
                          { localElement: 'patientname', element: 'PATIENTNAME' , usage: #RESULT },
                          { localElement: 'gender', element: 'GENDER' , usage: #RESULT },
                          { localElement: 'zage', element: 'Age' , usage: #RESULT },
                          { localElement: 'payername', element: 'PAYERNAME' , usage: #RESULT },
                          { localElement: 'doctorname', element: 'DOCTORNAME' , usage: #RESULT },
                          { localElement: 'zage_unit', element: 'Age_unit' , usage: #RESULT }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key opdbill,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata,
      patientname,
      patientid,
      gender,
      zage,
      zage_unit,
      payername,
      doctorname,
      payerhuid,
      chief_comp,
      hist_prest_illness,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      painscreening,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_score_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      painscore,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_mngt_done_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      painmanage,
      med_hist,
      fam_hist,
      soc_hist,
      curr_med,
      zphy_sbp,
      zphy_subp,
      zphy_prr,
      zphy_res,
      zphy_ht,
      zphy_wt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znutri_good,
      zappearance,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcard_ncpb_norm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcadr_hrm_norm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcard_npepi_norm,
      zcard_abnrm_fnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zresp_nre_norm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zresp_coa_norm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zresp_cop_norm,
      zresp_abnrm_fnd,
      zosef,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zhandedness,
      zmen_state,
      zgcs,
      zeo,
      zbvr,
      zbmr,
      zhead,
      zspeech,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zolfaction,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zcurnival_nurve_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcurnival_nurve,
      
      zcurnival_note,
      
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zbiceps,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zsupinator,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ztriceps,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zknee,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zankle,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zplantar,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhandedness_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zabdominal,
      zpathological,
      zcoordination,
      zspine,
      zpnaa,
      zsomi,
      zmuscu,
      diagnosis,
      investigation,
      med_advice,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhosp_required_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      hospitalization,
      elos,
      remarks,
      allergy,
      others,
      fdate,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

      contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _med : redirected to composition child ZHIMS_C_NEUROSURGERY_MED
}
