@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View  ZHIMS_I_OPD_PLASTIC_SURGERY'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_OPD_PLASTIC_SURGERY
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_PLASTIC_SURGERY
{
  key zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
            additionalBinding: [{ localElement: 'patientid', element: 'PATIENTID' , usage: #RESULT },
                                { localElement: 'patientname', element: 'PATIENTNAME' , usage: #RESULT },
                                { localElement: 'gender', element: 'GENDER' , usage: #RESULT },
                                { localElement: 'age', element: 'Age' , usage: #RESULT },
                                { localElement: 'age_unit', element: 'Age_unit' , usage: #RESULT },
                                { localElement: 'payername', element: 'PAYERNAME' , usage: #RESULT } ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key opd_bill,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Fetchm,
      patientname,
      payername,
      gender,
      age,
      age_unit,
      patientid,
      opddate,
      doctorname,
      doctorid,
      chief_comp,
      hist_prst_ill,
      allergy,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      work_injur,
      acciedent_injur,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'ZVH_INFORMANT', element: 'value_low'},
            distinctValues: true
            }]
      infromant,
      infrom_oth,
      @Consumption.valueHelpDefinition: [{ entity:{
             name: 'zvh_checkbox', element: 'value_low'},
             distinctValues: true
             }]
      pain_scrn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true
      }]
      pain_score,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      pain_manage,
      past_med_hist,
      family_hist,
      social_hist,
      curr_medi,
      phy_bp,
      phy_temp,
      phy_resp,
      phy_height,
      phy_weight,
      phy_pulse,
      phy_rhythm,
      phy_note,
      gen_phy_char,

      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gen_pallor,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gen_icterus,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gen_oedema,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gen_clubbing,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gen_lymphedema,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gen_nutriscreen,

      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      nutrition,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      prognosis,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      ear_app_norm,
      ear_app_norm_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      ear_good_def,
      ear_good_def_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      ear_phary_eryth,
      ear_phary_eryth_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      neu_cns,
      neu_cns_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      neu_sen_defi,
      neu_sen_defi_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      neu_dtr,
      neu_dtr_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      nec_ten_mess,
      nec_ten_mess_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      nec_thry_nod,
      nec_thry_nod_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gas_abdo,
      gas_abdo_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gas_hernias,
      gas_hernias_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      gas_heme_occ,
      gas_heme_occ_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      eye_pink_corn,
      eye_pink_corn_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      eye_perr,
      eye_perr_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      eye_fun_av,
      eye_fun_av_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      resp_norm,
      resp_norm_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      resp_ausc,
      resp_ausc_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      resp_perc,
      resp_perc_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      musc_ten_mess,
      musc_ten_mess_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      musc_thry_nod,
      musc_thry_nod_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      skin_rash,
      skin_rash_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      skin_tur_temp,
      skin_tur_temp_ab,
      exam_local,
      exam_measu,
      exam_other,
      prov_final_dia,
      treat_inves,
      treat_main,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      hos_requir,
      hos_stay,
      zdate,
      ztime,
      remarks,
      ifother,
      followdate,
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
      _med : redirected to composition child ZHIMS_C_OPD_PLASTIC_SURG_MED
}
