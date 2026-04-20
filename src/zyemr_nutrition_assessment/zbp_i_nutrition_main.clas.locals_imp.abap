CLASS lhc_nutritionmain DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR nutritionmain RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR nutritionmain RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR nutritionmain~setpredefined_data.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION nutritionmain~print_form RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR nutritionmain RESULT result.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_nutritionmain IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NUTRI_ASSE'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zi_nutrition_main IN LOCAL MODE
    ENTITY nutritionmain ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_nutri).

    LOOP AT it_nutri ASSIGNING FIELD-SYMBOL(<fs_nutri>).

      APPEND VALUE #(
   %tky = <fs_nutri>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_nutri>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NUTRI_ASSE'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zi_nutrition_main IN LOCAL MODE
    ENTITY nutritionmain ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    LOOP AT it_patient INTO DATA(wa_patient).

      SELECT SINGLE * FROM zshift_i_patient_reg WHERE patientid = @wa_patient-patient_code INTO @DATA(ls_patient).

      SELECT SINGLE uhid FROM zipd_adm WHERE patient_id = @wa_patient-patient_code INTO @DATA(lv_uhid).

      SELECT *
      FROM zinit_assess_v2
      WHERE patient_id = @wa_patient-patient_code
      ORDER BY date_time2 DESCENDING
      INTO @DATA(ls_assess)
      UP TO 1 ROWS.
      ENDSELECT.

      MODIFY ENTITIES OF zi_nutrition_main IN LOCAL MODE
      ENTITY nutritionmain
      UPDATE FIELDS ( patient_name age sex inp_no adm_date adm_time diagnosis past_medical_history )
      WITH VALUE #( ( %key = wa_patient-%key
                       %is_draft = wa_patient-%is_draft
                       patient_name    = ls_patient-fullname
                       age             = ls_patient-age
                       sex             = ls_patient-gender
                       inp_no          = ls_patient-admid
                       diagnosis       = ls_assess-provisional_diagnosis
                       past_medical_history = ls_assess-hist_past_illness
            %control  = VALUE #(
                         patient_name   = if_abap_behv=>mk-on
                         age             = if_abap_behv=>mk-on
                         sex             = if_abap_behv=>mk-on
                         inp_no          = if_abap_behv=>mk-on
                         diagnosis = if_abap_behv=>mk-on
                         past_medical_history = if_abap_behv=>mk-on
                        ) ) ).


    ENDLOOP.


  ENDMETHOD.

  METHOD print_form .

    TYPES: BEGIN OF st_row1,
             tab_date      TYPE znutrition_table-entry_date,
             tab_time      TYPE znutrition_table-entry_time,
             table_remarks TYPE znutrition_table-remarks,
             table_sign    TYPE znutrition_table-signature,
           END OF st_row1,

           BEGIN OF st_xml,
             pname               TYPE znutrition_main-patient_name,
             age                 TYPE znutrition_main-age,
             sex                 TYPE znutrition_main-sex,
             uhid                TYPE znutrition_main-patient_code,
             inpno               TYPE znutrition_main-inp_no,
             norm_cb             TYPE znutrition_main-normal_cb,
             diabetic_cb         TYPE i,
             renal_cb            TYPE i,
             rt_cb               TYPE i,
             liquid_cb           TYPE i,
             adm_date            TYPE znutrition_main-adm_date,
             diagnosis           TYPE znutrition_main-diagnosis,
             adm_time            TYPE znutrition_main-adm_time,
             comorbid            TYPE znutrition_main-comorbid,
             past_medical        TYPE znutrition_main-past_medical_history,
             past_surgical       TYPE znutrition_main-past_surgical_history,
             veg_cb              TYPE i,
             lacto_veg_cb        TYPE i,
             ovo_veg_cb          TYPE i,
             non_veg_cb          TYPE i,
             food_allergies      TYPE znutrition_main-food_intolerance,
             habits              TYPE znutrition_main-social_habit,
             height              TYPE znutrition_main-height,
             weight_val          TYPE znutrition_main-weight,
             diet                TYPE znutrition_main-diet,
             bmi                 TYPE znutrition_main-bmi,
             acitrom_cb          TYPE i,
             warfarin_cb         TYPE i,
             ace_cb              TYPE i,
             any_food_allergy    TYPE znutrition_main-food_allergy,
             weight_nochange_cb  TYPE i,
             weight_l5_cb        TYPE i,
             weight_eq5_cb       TYPE i,
             eight_g10_cb        TYPE i,
             weight_g15_cb       TYPE i,
             diet_nochange_cb    TYPE i,
             diet_semi_cb        TYPE i,
             diet_liquid_cb      TYPE i,
             diet_rt_cb          TYPE i,
             diet_starve_cb      TYPE i,
             gastro_nosymp_cb    TYPE i,
             gastro_nausea_cb    TYPE i,
             gastro_vomit_cb     TYPE i,
             gastro_diarr_cb     TYPE i,
             gastro_anorex_cb    TYPE i,
             cap_nodynf          TYPE i,
             cap_diff_ambu_cb    TYPE i,
             cap_subopti_cb      TYPE i,
             cap_bedridden_cb    TYPE i,
             cap_chair_cb        TYPE i,
             exam_well_def_cb    TYPE i,
             exam_slight_cb      TYPE i,
             exam_moderate_cb    TYPE i,
             exam_severe_cb      TYPE i,
             exam_subcutan_cb    TYPE i,
             oed_none_cb         TYPE i,
             oed_mild_cb         TYPE i,
             oed_moderate_cb     TYPE i,
             oed_severe_cb       TYPE i,
             oed_very_sev_cb     TYPE i,
             stress_none_cb      TYPE i,
             stress_mild_cb      TYPE i,
             stress_moderate_cb  TYPE i,
             stress_high_cb      TYPE i,
             stress_very_high_cb TYPE i,
             bmi_ge_24_cb        TYPE i,
             bmi_eq_24_cb        TYPE i,
             bmi_le_18_cb        TYPE i,
             albu_ge3_cb         TYPE i,
             albu_2_cb           TYPE i,
             albu_le2_cb         TYPE i,
             hb_ge11_cb          TYPE i,
             hb_11_cb            TYPE i,
             hb_le9_cb           TYPE i,
             wt_over_cb          TYPE i,
             wt_normal_cb        TYPE i,
             wt_under_cb         TYPE i,
             bmi_grow_over_cb    TYPE i,
             bmi_grow_normal_cb  TYPE i,
             bmi_grow_under_cb   TYPE i,
             eval_low_cb         TYPE i,
             eval_well_cb        TYPE i,
             eval_medium_cb      TYPE i,
             eval_moderate_cb    TYPE i,
             eval_high_cb        TYPE i,
             eval_severe_cb      TYPE i,
             risk_low_cb         TYPE i,
             risk_medium_cb      TYPE i,
             risk_high_cb        TYPE i,
             supplement          TYPE znutrition_main-supplement,
             name_sign           TYPE znutrition_main-name_sign,
             energy_req          TYPE znutrition_main-energy_req,
             prot_req            TYPE znutrition_main-protein_req,
             fluid_req           TYPE znutrition_main-fluid_req,
             en_cb               TYPE i,
             tpn_cb              TYPE i,
             ppn_cb              TYPE i,
             pn_en_cb            TYPE i,
             oral_cb             TYPE i,
             ng_cb               TYPE i,
             nj_cb               TYPE i,
             peg_cb              TYPE i,
             pej_cb              TYPE i,
             diet_pres           TYPE znutrition_main-diet_type,
             cal_pres            TYPE znutrition_main-total_calorie,
             protein_pres        TYPE znutrition_main-total_protein,
             fluid_res           TYPE znutrition_main-fluid_restrict,
             nutri_suppl         TYPE znutrition_main-nutri_supplement,
             bottom_sign         TYPE znutrition_main-doc_sign,
             sysdate             TYPE znutrition_main-doc_date,
             systime             TYPE znutrition_main-doc_time,
             row1                TYPE STANDARD TABLE OF st_row1 WITH DEFAULT KEY,
           END OF st_xml,

           BEGIN OF ty_form_body,
             form_name   TYPE c LENGTH 30,
             description TYPE c LENGTH 280,
             note        TYPE c LENGTH 30,
           END OF ty_form_body,

           BEGIN OF ty_template_body,
             xdp_template        TYPE xstring,
             template_name       TYPE c LENGTH 30,
             description         TYPE c LENGTH 280,
             note                TYPE c LENGTH 280,
             locale              TYPE c LENGTH 6,
             language            TYPE c LENGTH 280,
             master_language     TYPE c LENGTH 280,
             business_area       TYPE c LENGTH 280,
             business_department TYPE c LENGTH 280,
           END OF ty_template_body.

    DATA: lt_xml  TYPE STANDARD TABLE OF st_xml,
          wa_xml  TYPE st_xml,
          lt_row1 TYPE STANDARD TABLE OF st_row1,
          wa_row1 TYPE st_row1.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.


    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    "Read the data
    READ ENTITIES OF zi_nutrition_main IN LOCAL MODE
    ENTITY nutritionmain ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    "loop over patient to get the rows from fluid entries
    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).
      SELECT * FROM znutrition_table WHERE patient_code = @<fs_patient>-patient_code
                                     INTO TABLE @DATA(lt_NUTRITION_TABLE).

      "fill patient info (header)
      wa_xml-pname = <fs_patient>-patient_name.
      wa_xml-age = <fs_patient>-age.
      wa_xml-sex = <fs_patient>-sex.
      wa_xml-uhid = <fs_patient>-patient_code.
      wa_xml-inpno = <fs_patient>-inp_no.

      IF <fs_patient>-height IS NOT INITIAL AND <fs_patient>-weight IS NOT INITIAL.
       wa_xml-bmi = ( <fs_patient>-weight ) / ( ( <fs_patient>-height / 100 )  * ( <fs_patient>-height / 100 ) ).
      ENDIF.

      wa_xml-norm_cb = COND #( WHEN <fs_patient>-normal_cb EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-diabetic_cb = COND #( WHEN <fs_patient>-diabetic_cb EQ 'YES' THEN 1 ELSE 0  ).
      wa_xml-renal_cb = COND #( WHEN <fs_patient>-renal_cb EQ 'YES' THEN 1 ELSE 0  ).
      wa_xml-rt_cb = COND #( WHEN <fs_patient>-rt_cb EQ 'YES' THEN 1 ELSE 0  ).
      wa_xml-liquid_cb = COND #( WHEN <fs_patient>-liquid_cb EQ 'YES' THEN 1 ELSE 0  ).

      wa_xml-adm_date = <fs_patient>-adm_date.

*      SELECT SINGLE * FROM zinit_assess_v2 WHERE patient_code = @<fs_patient>-patient_code INTO @DATA(ls_assess).

*      wa_xml-diagnosis = ls_assess-chief_complaints.
*      wa_xml-past_medical = ls_assess-hist_past_illness.
      wa_xml-diagnosis = <fs_patient>-diagnosis.
      wa_xml-adm_time = <fs_patient>-adm_time.
      wa_xml-comorbid = <fs_patient>-comorbid.
      wa_xml-past_medical = <fs_patient>-past_medical_history.
      wa_xml-past_surgical = <fs_patient>-past_surgical_history.

      wa_xml-veg_cb = COND #( WHEN <fs_patient>-veg_cb EQ 'X' THEN 1 ELSE 0  ).
      wa_xml-lacto_veg_cb = COND #( WHEN <fs_patient>-lacto_veg_cb EQ 'X' THEN 1 ELSE 0  ).
      wa_xml-ovo_veg_cb = COND #( WHEN <fs_patient>-ovo_veg_cb EQ 'X' THEN 1 ELSE 0  ).
      wa_xml-non_veg_cb = COND #( WHEN <fs_patient>-non_veg_cb EQ 'X' THEN 1 ELSE 0  ).

      wa_xml-food_allergies = <fs_patient>-food_intolerance.
      wa_xml-habits = <fs_patient>-social_habit.
      wa_xml-height = <fs_patient>-height.
      wa_xml-weight_val = <fs_patient>-weight.
      wa_xml-diet = <fs_patient>-diet.
*      wa_xml-bmi = <fs_patient>-bmi.

      wa_xml-acitrom_cb = COND #( WHEN <fs_patient>-acitrom_cb EQ 'X' THEN 1 ELSE 0  ).
      wa_xml-warfarin_cb = COND #( WHEN <fs_patient>-warfarin_cb EQ 'X' THEN 1 ELSE 0  ).
      wa_xml-ace_cb = COND #( WHEN <fs_patient>-ace_cb EQ 'X' THEN 1 ELSE 0  ).

      wa_xml-any_food_allergy = <fs_patient>-food_allergy.


      CASE <fs_patient>-weight_loss .

        WHEN 'NO CHANGE' .
          wa_xml-weight_nochange_cb = 1 .
        WHEN '< 5% WT LOSS' .
          wa_xml-weight_l5_cb = 1 .
        WHEN '5 - 10% WT LOSS' .
          wa_xml-weight_eq5_cb = 1 .
        WHEN '> 10% OF USUAL WT' .
          wa_xml-eight_g10_cb = 1 .
        WHEN '> 15% OF USUAL WT' .
          wa_xml-weight_g15_cb = 1 .
      ENDCASE.

      CASE <fs_patient>-diet_intake .

        WHEN 'NO CHANGE' .
          wa_xml-diet_nochange_cb = 1 .
        WHEN 'SUBOPTIMAL SEMI-SOLID' .
          wa_xml-diet_semi_cb = 1 .
        WHEN 'LIQUID DIET' .
          wa_xml-diet_liquid_cb = 1 .
        WHEN 'RT' .
          wa_xml-diet_liquid_cb = 1 .
        WHEN 'STARVATION' .
          wa_xml-diet_starve_cb = 1 .
      ENDCASE.


      CASE <fs_patient>-gastro .

        WHEN 'NO' .
          wa_xml-gastro_nosymp_cb = 1 .
        WHEN 'NAUSEA' .
          wa_xml-gastro_nausea_cb = 1 .
        WHEN 'VOMITING' .
          wa_xml-gastro_vomit_cb = 1 .
        WHEN 'DIARRHEA' .
          wa_xml-gastro_diarr_cb = 1 .
        WHEN 'SEVERE ANOREXIA' .
          wa_xml-gastro_anorex_cb = 1 .

      ENDCASE.

      CASE <fs_patient>-func_cap .

        WHEN 'NO DYFUNCTION' .
          wa_xml-cap_nodynf = 1 .
        WHEN 'DIFFICULTY IN AMBULATION' .
          wa_xml-cap_diff_ambu_cb = 1 .
        WHEN 'SUBOPTIMAL WORK' .
          wa_xml-cap_subopti_cb = 1 .
        WHEN 'BEDRIDDEN < 2 WEEKS' .
          wa_xml-cap_bedridden_cb = 1 .
        WHEN 'BED/CHAIR RIDDEN > 2 WEEKS' .
          wa_xml-cap_chair_cb = 1 .

      ENDCASE.

      CASE <fs_patient>-phy_exam .

        WHEN 'WELL DEFINED MUSCLE' .
          wa_xml-exam_well_def_cb = 1 .
        WHEN 'SLIGHT DEPLETION' .
          wa_xml-exam_slight_cb = 1 .
        WHEN 'MODERATE DEPLETION' .
          wa_xml-exam_moderate_cb = 1 .
        WHEN 'SEVERE DEPLETION' .
          wa_xml-exam_severe_cb = 1 .
        WHEN 'SUBCUTANEOUS FAT OR MUSCLE LOSS' .
          wa_xml-exam_subcutan_cb = 1 .

      ENDCASE.

      CASE <fs_patient>-oedema .

        WHEN 'NONE' .
          wa_xml-oed_none_cb = 1 .
        WHEN 'MILD' .
          wa_xml-oed_mild_cb = 1 .
        WHEN 'MODERATE' .
          wa_xml-oed_moderate_cb = 1 .
        WHEN 'SEVERE' .
          wa_xml-oed_severe_cb = 1 .
        WHEN 'VERY SEVERE' .
          wa_xml-oed_very_sev_cb = 1  .

      ENDCASE.

      CASE <fs_patient>-stress .

        WHEN 'NONE' .
          wa_xml-stress_none_cb = 1 .
        WHEN 'MILD' .
          wa_xml-stress_mild_cb = 1 .
        WHEN 'MODERATE' .
          wa_xml-stress_moderate_cb = 1 .
        WHEN 'HIGH' .
          wa_xml-stress_high_cb = 1 .
        WHEN 'VERY HIGH' .
          wa_xml-stress_very_high_cb = 1  .
      ENDCASE.

      CASE <fs_patient>-bmi_check .

        WHEN '> 24.9' .
          wa_xml-bmi_ge_24_cb = 1 .
        WHEN '18.5 - 24.9' .
          wa_xml-bmi_eq_24_cb = 1 .
        WHEN '< 18.5' .
          wa_xml-bmi_le_18_cb = 1 .

      ENDCASE.

      CASE <fs_patient>-albumin .
        WHEN '> 3.4' .
          wa_xml-albu_ge3_cb = 1 .
        WHEN '2.5 - 3.4' .
          wa_xml-albu_2_cb = 1 .
        WHEN '< 2.5' .
          wa_xml-albu_le2_cb = 1 .
      ENDCASE.

      CASE <fs_patient>-hb_pregnant .
        WHEN '> 11' .
          wa_xml-hb_ge11_cb = 1 .
        WHEN '11 - 9' .
          wa_xml-hb_11_cb = 1 .
        WHEN '< 9' .
          wa_xml-hb_le9_cb = 1 .
      ENDCASE.

      CASE <fs_patient>-wt_age .
        WHEN 'Overweight ( > 85th percentile )' .
          wa_xml-wt_over_cb = 1 .
        WHEN 'Normal ( 5th to 85th percentile )' .
          wa_xml-wt_normal_cb = 1 .
        WHEN 'Underweight ( < 5th percentile )' .
          wa_xml-wt_under_cb = 1 .
      ENDCASE.

      CASE <fs_patient>-wt_bmi .
        WHEN 'Overweight( > 85th percentile )' .
          wa_xml-bmi_grow_over_cb = 1 .
        WHEN 'Normal( 5th to 85th percentile )' .
          wa_xml-bmi_grow_normal_cb = 1 .
        WHEN 'Underweight( < 5th percentile )' .
          wa_xml-bmi_grow_under_cb = 1 .
      ENDCASE.



      wa_xml-eval_low_cb = COND #( WHEN <fs_patient>-low_risk_cb EQ 'YES' THEN 1 WHEN <fs_patient>-low_risk_cb EQ 'NO' THEN 0 ).
      wa_xml-eval_well_cb = COND #( WHEN <fs_patient>-well_nourish_cb EQ 'YES' THEN 1 WHEN <fs_patient>-well_nourish_cb EQ 'NO' THEN 0 ).
      wa_xml-eval_medium_cb = COND #( WHEN <fs_patient>-med_risk_cb EQ 'YES' THEN 1 WHEN <fs_patient>-med_risk_cb EQ 'NO' THEN 0 ).
      wa_xml-eval_moderate_cb = COND #( WHEN <fs_patient>-mod_nourish_cb EQ 'YES' THEN 1 WHEN <fs_patient>-mod_nourish_cb EQ 'NO' THEN 0 ).
      wa_xml-eval_high_cb = COND #( WHEN <fs_patient>-high_risk_cb EQ 'YES' THEN 1 WHEN <fs_patient>-high_risk_cb EQ 'NO' THEN 0 ).
      wa_xml-eval_severe_cb = COND #( WHEN <fs_patient>-sev_nourish_cb EQ 'YES' THEN 1 WHEN <fs_patient>-sev_nourish_cb EQ 'NO' THEN 0 ).

      wa_xml-risk_low_cb = COND #( WHEN <fs_patient>-risk_level_low_cb EQ 'X' THEN 1 ELSE 0 ).
      wa_xml-risk_medium_cb = COND #( WHEN <fs_patient>-risk_level_mod_cb EQ 'X' THEN 1 ELSE 0 ).
      wa_xml-risk_high_cb = COND #( WHEN <fs_patient>-risk_level_high_cb EQ 'X' THEN 1 ELSE 0 ).

      wa_xml-supplement = <fs_patient>-supplement.
      wa_xml-name_sign = <fs_patient>-name_sign.
      wa_xml-energy_req = <fs_patient>-energy_req.
      wa_xml-prot_req = <fs_patient>-protein_req.
      wa_xml-fluid_req = <fs_patient>-fluid_req.

      wa_xml-en_cb = COND #( WHEN <fs_patient>-nutri_en_cb EQ 'YES' THEN 1 WHEN <fs_patient>-nutri_en_cb EQ 'NO' THEN 0 ).
      wa_xml-tpn_cb = COND #( WHEN <fs_patient>-NUTRI_tpn_cb EQ 'YES' THEN 1 WHEN <fs_patient>-NUTRI_tpn_cb EQ 'NO' THEN 0 ).
      wa_xml-ppn_cb = COND #( WHEN <fs_patient>-NUTRI_ppn_cb EQ 'YES' THEN 1 WHEN <fs_patient>-NUTRI_ppn_cb EQ 'NO' THEN 0 ).
      wa_xml-pn_en_cb = COND #( WHEN <fs_patient>-nutri_ppnen_cb EQ 'YES' THEN 1 WHEN <fs_patient>-nutri_ppnen_cb EQ 'NO' THEN 0 ).
      wa_xml-oral_cb = COND #( WHEN <fs_patient>-NUTRI_oral_cb EQ 'YES' THEN 1 WHEN <fs_patient>-NUTRI_oral_cb EQ 'NO' THEN 0 ).
      wa_xml-ng_cb = COND #( WHEN <fs_patient>-NUTRI_ng_cb EQ 'YES' THEN 1 WHEN <fs_patient>-NUTRI_ng_cb EQ 'NO' THEN 0 ).
      wa_xml-nj_cb = COND #( WHEN <fs_patient>-NUTRI_nj_cb EQ 'YES' THEN 1 WHEN <fs_patient>-NUTRI_nj_cb EQ 'NO' THEN 0 ).
      wa_xml-peg_cb = COND #( WHEN <fs_patient>-NUTRI_peg_cb EQ 'YES' THEN 1 WHEN <fs_patient>-NUTRI_peg_cb EQ 'NO' THEN 0 ).
      wa_xml-pej_cb = COND #( WHEN <fs_patient>-NUTRI_pej_cb EQ 'YES' THEN 1 WHEN <fs_patient>-NUTRI_pej_cb EQ 'NO' THEN 0 ).

      wa_xml-diet_pres = <fs_patient>-diet_type.
      wa_xml-cal_pres = <fs_patient>-total_calorie.
      wa_xml-protein_pres = <fs_patient>-total_protein.
      wa_xml-fluid_res = <fs_patient>-fluid_restrict.
      wa_xml-nutri_suppl = <fs_patient>-nutri_supplement.
      wa_xml-bottom_sign = <fs_patient>-doc_sign.
      wa_xml-sysdate = sys_date.
      wa_xml-systime = systime_local.


      LOOP AT LT_nutrition_table ASSIGNING FIELD-SYMBOL(<fs_NUTRITION_entry>) .

        wa_row1-tab_date      = <fs_nutrition_entry>-entry_date .
        wa_row1-tab_time      = <fs_nutrition_entry>-entry_time .
        wa_row1-table_remarks = <fs_nutrition_entry>-remarks .
        wa_row1-table_sign    = <fs_nutrition_entry>-signature .
        APPEND wa_row1 TO lt_row1.
        CLEAR wa_row1.

      ENDLOOP.


      MOVE-CORRESPONDING lt_row1 TO wa_xml-row1.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_nutrition_assessment SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_pres) =
            cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

          "adding headers
          DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
          lo_web_http_request_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_pres) = http_response_pres->get_status( ).
          DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


          DATA(cookies_pres) = http_response_pres->get_cookies(  ).
          DATA(http_response_body_pres) =  http_response_pres->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                                ).
          LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
            lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                           i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
          ENDLOOP.
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
          DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
          DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
          DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

      LOOP AT itab_pres INTO DATA(ls_tab_pres).

        IF sy-tabix EQ 1.
          SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZNUTRITION_ASSESSMENT' ).

          "create HTTP client by destination
          DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

          "adding headers
          DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
          lo_web_http_request2_pres->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
          DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


          DATA lr_data_pres TYPE REF TO data.
          lr_data_pres = /ui2/cl_json=>generate(
            json        = lv_response2_pres
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data_pres IS BOUND.
            ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
            __json2abap(
              EXPORTING
                ir_input_data = <data3>
              CHANGING
                cr_abap_data  = rs_form
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZNUTRITION_ASSESSMENT/templates/ZNUTRITION_ASSESSMENT' ).

          "create HTTP client by destination
          DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

          "adding headers
          DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
          lo_web_http_request3_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
*              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZDAILY_INTAKE_OUTPUT"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.
          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      DATA lr_data4 TYPE REF TO data.
      lr_data4 = /ui2/cl_json=>generate(
        json        = lv_response3_pres
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data4 IS BOUND.
        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
        __json2abap(
          EXPORTING
            ir_input_data = <data4>
          CHANGING
            cr_abap_data  = rs_template
        ).
      ENDIF.

**********************************************************************
      TRY.
          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
*             iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf)
*             ev_pages        = DATA(lv_pages)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_patient>-attachment = lv_pdf.
      <fs_patient>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Nutrition Assessment_' <fs_patient>-patient_code  INTO <fs_patient>-filename.

      MODIFY ENTITIES OF zi_nutrition_main IN LOCAL MODE
      ENTITY nutritionmain
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_patient )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zi_nutrition_main IN LOCAL MODE
      ENTITY nutritionmain
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP. "loop over it_patient

    .
  ENDMETHOD.

  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
