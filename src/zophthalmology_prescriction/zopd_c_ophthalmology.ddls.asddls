@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Ophthalmology'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZOPD_C_OPHTHALMOLOGY
  provider contract transactional_query
  as projection on zopd_i_ophthalmology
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
                          { localElement: 'zdate', element: 'bookdate' , usage: #RESULT },
                          { localElement: 'payername', element: 'PAYERNAME' , usage: #RESULT },
                          { localElement: 'doctorname', element: 'DOCTORNAME' , usage: #RESULT },
                          { localElement: 'zage_unit', element: 'Age_unit' , usage: #RESULT }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key opdbill,

      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata,
      patientname,
      doctorname,
      patientid,
      gender,
      zage,
      zage_unit,
      payername,
      payerhuid,
      zdate,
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
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zdiabetes,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zhyper,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcad,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zsurgery,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zfami_diab,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zfami_hyper,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zfami_cad,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zfami_eye_dise,
      zfami_others,
      zsocial_hist,
      zcurr_medi,
      zphy_hr,
      zphy_bp,
      zphy_rr,
      zphy_temp,
      zphy_ht,
      zphy_wt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znutri_good,
      zappearance,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zappa,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zorient,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ziji,
      zphy_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcni,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znsd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      dtris,
      zneoro_abnrmfnd,
      zother_comm,
      zuncorr_re,
      zuncorr_le,
      zcorr_re,
      zcorr_le,
      zvis_acpt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zocular_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zocular_le,
      zocular_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcover_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcover_le,
      zcover_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcon_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcon_le,
      zcon_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_lid_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_lid_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_lg_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_lg_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_lds_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_lds_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_orbit_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_orbit_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_pln_r,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zadn_pln_l,
      zadn_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zconj_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zconj_le,
      zconj_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcornea_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcornea_le,
      zcornea_other_comm,
      zcornea_abnrmfnd,
      zcornea_abnrmfnd2,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zante_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zante_le,
      zante_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zexam_lris_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zexam_lris_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zexam_pupil_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zexam_pupil_le,
      zexam_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zlens_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zlens_le,
      zlens_other_com,
      zlens_re_abnrmfnd,
      zlens_le_abnrmfnd,
      zintra_pres_re,
      zintra_pres_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zfund_exam,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_size_r,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_size_l,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_appea_r,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_appea_l,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_nfl_r,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_nfl_l,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_cd_r,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zoptic_cd_l,
      zoptic_other_com,
      zoptic_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zretina_ves_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zretina_ves_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zretina_mas_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zretina_mas_le,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zretina_peri_re,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zretina_peri_le,
      zretina_other_com,
      zretina_abnrmfnd,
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
      _med : redirected to composition child ZHIMS_C_OPTHALMOLOGY_MED
}
