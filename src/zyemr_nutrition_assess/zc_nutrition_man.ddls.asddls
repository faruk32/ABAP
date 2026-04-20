@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Nutrition Table'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true

define root view entity ZC_NUTRITION_MAN
  provider contract transactional_query
  as projection on ZI_NUTRITION_MAN
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Patient ID:'
  key patient_code,
      @EndUserText.label: 'UHID No:'
      uhid,
      @EndUserText.label: 'Admission No:'
      inp_no,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'FullName' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @EndUserText.label: 'Patient Name'
      patient_name,
      @EndUserText.label: 'Age'
      age,
      @EndUserText.label: 'Sex'
      sex,
      @EndUserText.label: 'Normal'
      normal_cb,
      @EndUserText.label: 'Diabetic'
      diabetic_cb,
      @EndUserText.label: 'Renal'
      renal_cb,
      @EndUserText.label: 'RT'
      rt_cb,
      @EndUserText.label: 'Liquid'
      liquid_cb,
      @EndUserText.label: 'Admission Date'
      adm_date,
      @EndUserText.label: 'Admission Time'
      adm_time,
      @EndUserText.label: 'Co-morbidities'
      comorbid,
      @EndUserText.label: 'Past medical history'
      past_medical_history,
      @EndUserText.label: 'Past surgical history'
      past_surgical_history,
      @EndUserText.label: 'Vegetarian'
      veg_cb,
      @EndUserText.label: 'Lacto vegetarian'
      lacto_veg_cb,
      @EndUserText.label: 'Ovo vegetarian'
      ovo_veg_cb,
      @EndUserText.label: 'Non vegetarian'
      non_veg_cb,
      @EndUserText.label: 'Food allergies and intolerances'
      food_intolerance,
      @EndUserText.label: 'Social Habits'
      social_habit,
      @EndUserText.label: 'Height(in cm)'
      height,
      @EndUserText.label: 'Weight(in Kg)'
      weight,
      @EndUserText.label: 'Diet'
      diet,
      @EndUserText.label: 'BMI(in Kg/m2)'
      bmi,
      @EndUserText.label: 'Acitrom'
      acitrom_cb,
      @EndUserText.label: 'Warfarin'
      warfarin_cb,
      @EndUserText.label: 'ACE inhibitor'
      ace_cb,
      @EndUserText.label: 'Any Food Allergy:'
      food_allergy,
      @EndUserText.label: 'Weight Loss'
      weight_loss,
      @EndUserText.label: 'Dietary Intake'
      diet_intake,
      @EndUserText.label: 'Gastro Intestinal Symptom'
      gastro,
      @EndUserText.label: 'Functional Capacity'
      func_cap,
      @EndUserText.label: 'Physical Examination'
      phy_exam,
      @EndUserText.label: 'Oedema/Ascites'
      oedema,
      @EndUserText.label: 'Metabolic Stress Factor'
      stress,
      @EndUserText.label: 'BMI(in Kg/m2)'
      bmi_check,
      @EndUserText.label: 'Albumin(glDL)'
      albumin,
      @EndUserText.label: 'HB for pregnant females(glDL)'
      hb_pregnant,
      @EndUserText.label: 'Wt for age(for birth to 2 years)'
      wt_age,
      @EndUserText.label: 'BMI(for 2-18 Years)(ref growth chart)'
      wt_bmi,
      @EndUserText.label: 'Low Risk'
      low_risk_cb,
      @EndUserText.label: 'Medium Risk'
      med_risk_cb,
      @EndUserText.label: 'High Risk'
      high_risk_cb,
      @EndUserText.label: 'Well Nourished'
      well_nourish_cb,
      @EndUserText.label: 'Moderately Malnourished'
      mod_nourish_cb,
      @EndUserText.label: 'Severely Malnourished'
      sev_nourish_cb,
      @EndUserText.label: 'Low Risk'
      risk_level_low_cb,
      @EndUserText.label: 'Medium Risk'
      risk_level_mod_cb,
      @EndUserText.label: 'High Risk'
      risk_level_high_cb,
      @EndUserText.label: 'Supplement Used if any :'
      supplement,
      @EndUserText.label: 'Name and Signature of Dietitian :'
      name_sign,
      @EndUserText.label: 'Date :'
      diet_date,
      @EndUserText.label: 'Time :'
      diet_time,
      @EndUserText.label: 'Energy Requirement :'
      energy_req,
      @EndUserText.label: 'Protein Requirement :'
      protein_req,
      @EndUserText.label: 'Fluid Requirement :'
      fluid_req,
      @EndUserText.label: 'EN'
      nutri_en_cb,
      @EndUserText.label: 'TPN'
      nutri_tpn_cb,
      @EndUserText.label: 'PPN'
      nutri_ppn_cb,
      @EndUserText.label: 'PN-EN'
      nutri_ppnen_cb,
      @EndUserText.label: 'ORAL'
      nutri_oral_cb,
      @EndUserText.label: 'NG'
      nutri_ng_cb,
      @EndUserText.label: 'NJ'
      nutri_nj_cb,
      @EndUserText.label: 'PEG'
      nutri_peg_cb,
      @EndUserText.label: 'PEJ'
      nutri_pej_cb,
      @EndUserText.label: 'Type of diet prescribed :'
      diet_type,
      @EndUserText.label: 'Total calories prescribed(kcal) :'
      total_calorie,
      @EndUserText.label: 'Total protein prescribed (gm) :'
      total_protein,
      @EndUserText.label: 'Fluid restriction (if any) :'
      fluid_restrict,
      @EndUserText.label: 'Nutritional Supplement Prescibed :'
      nutri_supplement,
      @EndUserText.label: 'Signature :'
      doc_sign,
      @EndUserText.label: 'Date :'
      doc_date,
      @EndUserText.label: 'Date :'
      doc_time,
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
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _nutritable : redirected to composition child ZC_NUTRI_TAB // Make association public
}
