@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'OPD Dermatology'
@Metadata.allowExtensions: true
define root view entity ZOPD_C_DERMATOLOGY
  provider contract transactional_query
  as projection on ZOPD_I_DERMATOLOGY
{
  key zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
       additionalBinding: [{ localElement: 'patientid', element: 'PATIENTID' , usage: #RESULT },
                           { localElement: 'patientname', element: 'PATIENTNAME' , usage: #RESULT },
                           { localElement: 'gender', element: 'GENDER' , usage: #RESULT },
                           { localElement: 'zage', element: 'Age' , usage: #RESULT },
                           { localElement: 'zdate', element: 'bookdate' , usage: #RESULT },
                           { localElement: 'zage_unit', element: 'Age_unit' , usage: #RESULT },
                           { localElement: 'doctorname', element: 'DOCTORNAME' , usage: #RESULT },
                           { localElement: 'payername', element: 'PAYERNAME' , usage: #RESULT } ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key opd_bill,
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
      zdate,
      zchief_comp,
      zhist_prst_ill,
      zallregy_pro,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zpain_scrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_score_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zpain_score,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_mngt_done_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zpain_mngt,
      zpain_loc,
      zpain_dura,
      zpain_char,
      zpain_freq,
      zpast_med_hist,
      zfamily_hist,
      zsocial_hist,
      zcurr_medi,
      zphy_sbp,
      zphy_subp,
      zphy_prr,
      zphy_res,
      zphy_temp,
      zphy_ht,
      zphy_wt,
      zphy_bmi,
      zphy_wc,
      zphy_rhy,
      zphy_note,
      zgap_deve,
      zgap_nutri,
      zgap_others,
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_PROGNOSIS', element: 'value_low'}, distinctValues: true}]
      zgap_prg,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zrtvs,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zwdwn,
      zcons_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zdcoc,
      zextre_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zappa,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zaao,
      zneu_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ncal,
      zeye_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ztnom,
      zneck_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zlym_neck,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zlym_axillae,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zlym_groin,

      zlym_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zacol,
      zgastro_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zpepi,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zpr,
      zcard_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znoom,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znltgt,
      zear_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zjmn,
      zmuscu_abnrmfnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znsbh,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zipsst,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zhfan,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      znin,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcbaan,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zabn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zggban,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zbin,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zruein,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zluein,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zrlein,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zllein,

      zskin_abnrmfnd,
      zpro_dia,
      ztreat_inv_pln,
      ztreat_mlt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhosp_required_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ztreat_hosp,
      ztreat_extm_len,
      remarks,
      ifother,
      followdate,
      @Semantics.largeObject:{ mimeType: 'derma_mimetype', fileName: 'derma_filename',

      contentDispositionPreference: #INLINE }
      derma_attachment,
      @Semantics.mimeType: true
      derma_mimetype,
      derma_filename,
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
      
      _med : redirected to composition child ZOPD_C_DERMO_MED
}
