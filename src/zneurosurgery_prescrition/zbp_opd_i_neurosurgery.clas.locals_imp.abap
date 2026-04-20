CLASS lhc_zopd_i_neurosurgery DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zopd_i_neurosurgery RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zopd_i_neurosurgery RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_neurosurgery~setpredefined_data.
    METHODS neuro FOR MODIFY
      IMPORTING keys FOR ACTION zopd_i_neurosurgery~neuro.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zopd_i_neurosurgery RESULT result.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_neurosurgery~fetchpreviousdata.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zopd_i_neurosurgery\_med.

    METHODS:
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zopd_i_neurosurgery IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
  ENTITY zopd_i_neurosurgery
  ALL  FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(lt_neurosurgery).

    LOOP AT lt_neurosurgery ASSIGNING FIELD-SYMBOL(<fs_neurosurgery>).
      APPEND VALUE #( %tky = <fs_neurosurgery>-%tky

              %field-painscore = COND #( WHEN <fs_neurosurgery>-painscreening = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-elos = COND #( WHEN <fs_neurosurgery>-hospitalization = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-patientname = COND #( WHEN <fs_neurosurgery>-patientname IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-patientid = COND #( WHEN <fs_neurosurgery>-patientid IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-gender = COND #( WHEN <fs_neurosurgery>-gender IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zage = COND #( WHEN <fs_neurosurgery>-zage IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zage_unit = COND #( WHEN <fs_neurosurgery>-zage_unit IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-payername = COND #( WHEN <fs_neurosurgery>-payername IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-doctorname = COND #( WHEN <fs_neurosurgery>-doctorname IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )

       ) TO result.

    ENDLOOP.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NEUROSUR'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
    ENTITY zopd_i_neurosurgery ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_card).
    LOOP AT  lt_card INTO DATA(ls_card).

      APPEND VALUE #(
    %tky = ls_card-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-neuro  = COND #( WHEN ls_card-%is_draft = if_abap_behv=>mk-off OR ls_auth_seritem-readflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.


  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
       ENTITY zopd_i_neurosurgery ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_neuro).
    LOOP AT it_neuro INTO DATA(wa_neuro).


      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_neuro-opdbill INTO @DATA(ls_nur_detl).

      MODIFY ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
      ENTITY zopd_i_neurosurgery
      UPDATE FIELDS ( zphy_sbp zphy_subp zphy_prr zphy_res  zphy_ht zphy_wt  )
      WITH VALUE #( ( %key = wa_neuro-%key
                      %is_draft = wa_neuro-%is_draft

                      zphy_subp          =  ls_nur_detl-bodypres
                      zphy_res           =  ls_nur_detl-resprate
                      zphy_ht            =  ls_nur_detl-height
                      zphy_wt            =  ls_nur_detl-weight
                      zphy_prr           = ls_nur_detl-pulse
*                      zphy_sbp        =  ls_nur_detl-
*                      phy_rhythm       =  ls_nur_detl-resprate
                  %control  = VALUE #(

                      zphy_subp           = if_abap_behv=>mk-on
                      zphy_res            = if_abap_behv=>mk-on
                      zphy_ht             = if_abap_behv=>mk-on
                      zphy_wt             = if_abap_behv=>mk-on
                      zphy_prr            = if_abap_behv=>mk-on

*                      phypulse        = if_abap_behv=>m7

                       ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD neuro.

**********************************************************************
    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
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
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
**********************************************************************

    TYPES: BEGIN OF ty_nre,
             nre_y TYPE string,
             nre_n TYPE string,
           END OF ty_nre.

    TYPES: BEGIN OF ty_coa,
             coa_y TYPE string,
             coa_n TYPE string,
           END OF ty_coa.

    TYPES: BEGIN OF ty_cop,
             cop_y TYPE string,
             cop_n TYPE string,
           END OF ty_cop.

    TYPES: BEGIN OF ty_ncpb,
             ncpb_y TYPE string,
             ncpb_n TYPE string,
           END OF ty_ncpb.

    TYPES: BEGIN OF ty_hrm,
             hrm_y TYPE string,
             hrm_n TYPE string,
           END OF ty_hrm.

    TYPES: BEGIN OF ty_npepi,
             npepi_y TYPE string,
             npepi_n TYPE string,
           END OF ty_npepi.

    TYPES: BEGIN OF ty_biceps,
             biceps_r TYPE string,
             biceps_l TYPE string,
           END OF ty_biceps.

    TYPES: BEGIN OF ty_supinator,
             supinator_r TYPE string,
             supinator_l TYPE string,
           END OF ty_supinator.

    TYPES: BEGIN OF ty_triceps,
             triceps_r TYPE string,
             triceps_l TYPE string,
           END OF ty_triceps.

    TYPES: BEGIN OF ty_knee,
             knee_r TYPE string,
             knee_l TYPE string,
           END OF ty_knee.

    TYPES: BEGIN OF ty_ankle,
             ankle_r TYPE string,
             ankle_l TYPE string,
           END OF ty_ankle.

    TYPES: BEGIN OF ty_plantar,
             plantar_r TYPE string,
             plantar_l TYPE string,
           END OF ty_plantar.

    TYPES: BEGIN OF ty_abdominal,
             abdominal_r TYPE string,
             abdominal_l TYPE string,
           END OF ty_abdominal.

    TYPES: BEGIN OF ty_table4,
             plantar   TYPE ty_plantar,
             abdominal TYPE ty_abdominal,
           END OF ty_table4.

    TYPES: BEGIN OF ty_resp_abnrmfnd,
             resp_abnrmfnd TYPE string,
           END OF ty_resp_abnrmfnd.

    TYPES: BEGIN OF ty_card_abnrmfnd,
             card_abnrmfnd TYPE string,
           END OF ty_card_abnrmfnd.

    TYPES: BEGIN OF ty_medicine,
             medicine_name TYPE c LENGTH 255,
             route         TYPE c LENGTH 15,
             dosage        TYPE c LENGTH 20,
             value         TYPE c LENGTH 3,
             duration      TYPE c LENGTH 10,
             when          TYPE c LENGTH 20,
           END OF ty_medicine.
    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.

    TYPES: BEGIN OF ty_form1,
             opd_bill          TYPE string,
             patname           TYPE string,
             doc_name          TYPE string,
             bill_date         TYPE string,
             pat_age           TYPE string,
             uhid              TYPE string,
             gender            TYPE string,
             vist_date         TYPE string,
             payername         TYPE string,
             chief_comp        TYPE string,
             his_prest_illness TYPE string,
             allergy           TYPE string,
             nopain            TYPE string,
             pain              TYPE string,
             pain_score        TYPE string,
             pmd_no            TYPE string,
             pmd_yes           TYPE string,
             past_medi         TYPE string,
             family_hist       TYPE string,
             social_hist       TYPE string,
             current_medi      TYPE string,
             sitting_blood     TYPE string,
             pulse_rate        TYPE string,
             respiration       TYPE string,
             temperature       TYPE string,
             height            TYPE string,
             weight            TYPE string,
             appearance        TYPE string,
             nutri_yes         TYPE string,
             nutri_no          TYPE string,
*             resp_abnrmfnd     TYPE string,
*             card_abnrmfnd     TYPE string,
             other_systems     TYPE string,
             handed_right      TYPE string,
             handed_left       TYPE string,
             mental_state      TYPE string,
             gcs               TYPE string,
             eo                TYPE string,
             bvr               TYPE string,
             bmr               TYPE string,
             head              TYPE string,
             speech            TYPE string,
             olf_right         TYPE string,
             olf_left          TYPE string,
             visual_acuity     TYPE string,
             iii               TYPE string,
             v                 TYPE string,
             vii               TYPE string,
             viii              TYPE string,
             ix                TYPE string,
             xii               TYPE string,
             pathological      TYPE string,
             coordination      TYPE string,
             spine             TYPE string,
             pdfd              TYPE string,
             inv_plan          TYPE string,
             medi_adv          TYPE string,
             hr_yes            TYPE string,
             hr_no             TYPE string,
             elos              TYPE string,
             curr_date         TYPE string,
             curr_time         TYPE string,
             signature         TYPE zattach,
             remarks           TYPE string,
             if_other          TYPE string,
             flw_date          TYPE string,
             doctor_name       TYPE string,
             degree            TYPE string,
             registration      TYPE string,
             pnaa              TYPE string,
             somi              TYPE string,
             muscu             TYPE string,
             nre               TYPE STANDARD TABLE OF ty_nre WITH NON-UNIQUE DEFAULT KEY,
             coa               TYPE STANDARD TABLE OF ty_coa WITH NON-UNIQUE DEFAULT KEY,
             cop               TYPE STANDARD TABLE OF ty_cop WITH NON-UNIQUE DEFAULT KEY,
             ncpb              TYPE STANDARD TABLE OF ty_ncpb WITH NON-UNIQUE DEFAULT KEY,
             hrm               TYPE STANDARD TABLE OF ty_hrm WITH NON-UNIQUE DEFAULT KEY,
             npepi             TYPE STANDARD TABLE OF ty_npepi WITH NON-UNIQUE DEFAULT KEY,
             biceps            TYPE STANDARD TABLE OF ty_biceps WITH NON-UNIQUE DEFAULT KEY,
             supinator         TYPE STANDARD TABLE OF ty_supinator WITH NON-UNIQUE DEFAULT KEY,
             triceps           TYPE STANDARD TABLE OF ty_triceps WITH NON-UNIQUE DEFAULT KEY,
             knee              TYPE STANDARD TABLE OF ty_knee WITH NON-UNIQUE DEFAULT KEY,
             ankle             TYPE STANDARD TABLE OF ty_ankle WITH NON-UNIQUE DEFAULT KEY,
             plantar           TYPE STANDARD TABLE OF ty_plantar WITH NON-UNIQUE DEFAULT KEY,
             abdominal         TYPE STANDARD TABLE OF ty_abdominal WITH NON-UNIQUE DEFAULT KEY,
             medicine          TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             note              TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             resp_abnrmfnd     TYPE STANDARD TABLE OF ty_resp_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             card_abnrmfnd     TYPE STANDARD TABLE OF ty_card_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_form1.

    DATA: wa_final TYPE ty_form1.
    DATA: it_nre           TYPE STANDARD TABLE OF ty_nre,
          wa_nre           TYPE ty_nre,
          it_coa           TYPE STANDARD TABLE OF ty_coa,
          wa_coa           TYPE ty_coa,
          it_cop           TYPE STANDARD TABLE OF ty_cop,
          wa_cop           TYPE ty_cop,
          it_ncpb          TYPE STANDARD TABLE OF ty_ncpb,
          wa_ncpb          TYPE ty_ncpb,
          it_hrm           TYPE STANDARD TABLE OF ty_hrm,
          wa_hrm           TYPE ty_hrm,
          it_npepi         TYPE STANDARD TABLE OF ty_npepi,
          wa_npepi         TYPE ty_npepi,
          it_biceps        TYPE STANDARD TABLE OF ty_biceps,
          wa_biceps        TYPE ty_biceps,
          it_supinator     TYPE STANDARD TABLE OF ty_supinator,
          wa_supinator     TYPE ty_supinator,
          it_triceps       TYPE STANDARD TABLE OF ty_triceps,
          wa_triceps       TYPE ty_triceps,
          it_knee          TYPE STANDARD TABLE OF ty_knee,
          wa_knee          TYPE ty_knee,
          it_ankle         TYPE STANDARD TABLE OF ty_ankle,
          wa_ankle         TYPE ty_ankle,
          it_plantar       TYPE STANDARD TABLE OF ty_plantar,
          wa_plantar       TYPE ty_plantar,
          it_abdominal     TYPE STANDARD TABLE OF ty_abdominal,
          wa_abdominal     TYPE ty_abdominal,
          it_resp_abnrmfnd TYPE STANDARD TABLE OF ty_resp_abnrmfnd,
          wa_resp_abnrmfnd TYPE ty_resp_abnrmfnd,
          it_card_abnrmfnd TYPE STANDARD TABLE OF ty_card_abnrmfnd,
          wa_card_abnrmfnd TYPE ty_card_abnrmfnd,
          it_medicine      TYPE STANDARD TABLE OF ty_medicine,
          wa_medicine      TYPE ty_medicine.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
    ENTITY zopd_i_neurosurgery
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(lt_neurosurgery_pdf).

    READ ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
    ENTITY zopd_i_neurosurgery BY \_med
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_med_pdf).

    LOOP AT lt_neurosurgery_pdf INTO DATA(wa_neuro).

      SELECT SINGLE * FROM zneurosurg_pres WHERE zuid EQ @wa_neuro-zuid INTO @DATA(temp_neuro).
      IF sy-subrc EQ 0.
        wa_final-opd_bill  = wa_neuro-opdbill.
        wa_final-uhid      = wa_neuro-patientid.
*        wa_final-patname   = wa_neuro-patientname.
        wa_final-gender    = wa_neuro-gender.
        wa_final-payername = wa_neuro-payername.

        SELECT SINGLE * FROM zopd_bill WHERE opd_bill EQ @wa_neuro-opdbill INTO @DATA(ls_opd_bill).
        SELECT SINGLE * FROM zclinic_book WHERE opd_id EQ @wa_neuro-opdbill INTO @DATA(ls_opd_it).

        wa_final-doc_name = ls_opd_it-docname.

        wa_final-bill_date = ls_opd_bill-zdate.
        wa_final-vist_date = ls_opd_bill-zdate.

        SELECT SINGLE * FROM zpatient_reg WHERE customerid = @wa_neuro-patientid INTO @DATA(wa_patient).

        DATA: e_months TYPE i,
              e_days   TYPE i,
              e_years  TYPE i,
              e_year   TYPE string,
              e_month  TYPE string,
              e_day    TYPE string.


        DATA(obj_class) = NEW zdate_to_age(  ).

        obj_class->date_to_age( EXPORTING i_from_date = wa_patient-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).


        e_year = e_years.
        e_month = e_months.
        e_day = e_days.

        IF wa_patient-zdob IS INITIAL.
          SHIFT wa_patient-zage LEFT DELETING LEADING '0'.
          CONCATENATE wa_patient-zage wa_patient-zage_unit INTO wa_final-pat_age SEPARATED BY space.
        ELSE.

          IF e_year IS INITIAL OR e_month IS INITIAL.
            CONCATENATE e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.
          ELSEIF e_year IS INITIAL.
            CONCATENATE e_month 'Months' e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.
          ELSE.
            CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.

          ENDIF.

        ENDIF.

        CONCATENATE wa_patient-ztitle wa_patient-zfname wa_patient-zmname wa_patient-zlname INTO wa_final-patname SEPARATED BY space.
        wa_final-chief_comp = wa_neuro-chief_comp.
        wa_final-his_prest_illness = wa_neuro-hist_prest_illness.
        wa_final-allergy = wa_neuro-allergy.

        IF wa_neuro-painscreening EQ 'YES'.
          wa_final-nopain = '0'.
          wa_final-pain = '1'.
        ELSEIF wa_neuro-painscreening EQ 'NO'.
          wa_final-nopain = '1'.
          wa_final-pain = '0'.
        ENDIF.

        wa_final-pain_score = wa_neuro-painscore.

        IF wa_neuro-painmanage EQ 'YES'.
          wa_final-pmd_yes = '1'.
          wa_final-pmd_no = '0'.
        ELSEIF wa_neuro-painmanage EQ 'NO'.
          wa_final-pmd_yes = '0'.
          wa_final-pmd_no = '1'.
        ENDIF.

        IF wa_neuro-znutri_good EQ 'YES'.
          wa_final-nutri_yes = '1'.
          wa_final-nutri_no = '0'.
        ELSEIF wa_neuro-znutri_good EQ 'NO'.
          wa_final-nutri_yes = '0'.
          wa_final-nutri_no = '1'.
        ENDIF.

        wa_final-past_medi = wa_neuro-med_hist.
        wa_final-family_hist = wa_neuro-fam_hist.
        wa_final-social_hist = wa_neuro-soc_hist.
        wa_final-current_medi = wa_neuro-curr_med.
        wa_final-sitting_blood = wa_neuro-zphy_sbp.
        wa_final-pulse_rate = wa_neuro-zphy_prr.
        wa_final-respiration = wa_neuro-zphy_res.
        wa_final-temperature = wa_neuro-zphy_subp.
        wa_final-height = wa_neuro-zphy_ht.
        wa_final-weight = wa_neuro-zphy_wt.
        wa_final-other_systems = wa_neuro-zosef.
        wa_final-pdfd = wa_neuro-diagnosis.
        wa_final-medi_adv = wa_neuro-med_advice.
        wa_final-inv_plan = wa_neuro-investigation.

        IF wa_neuro-hospitalization EQ 'YES'.
          wa_final-hr_no = '0'.
          wa_final-hr_yes = '1'.
        ELSEIF wa_neuro-hospitalization EQ 'NO'.
          wa_final-hr_no = '1'.
          wa_final-hr_yes = '0'.
        ENDIF.

        wa_final-elos = wa_neuro-elos.
        wa_final-curr_date = sys_date.
        wa_final-curr_time = systime_local.
        wa_final-remarks          = wa_neuro-remarks.
        wa_final-if_other         = wa_neuro-others.
        wa_final-flw_date         = wa_neuro-fdate.

        IF wa_neuro-zresp_nre_norm EQ 'YES'.
          wa_nre-nre_y = 'Yes'.
          wa_nre-nre_n = 'No'.
        ELSEIF wa_neuro-zresp_nre_norm EQ 'NO'.
          wa_nre-nre_y = 'No'.
          wa_nre-nre_n = 'Yes'.
        ENDIF.

        IF wa_neuro-zresp_coa_norm EQ 'YES'.
          wa_coa-coa_y = 'Yes'.
          wa_coa-coa_n = 'No'.
        ELSEIF wa_neuro-zresp_coa_norm EQ 'NO'.
          wa_coa-coa_y = 'No'.
          wa_coa-coa_n = 'Yes'.
        ENDIF.

        IF wa_neuro-zresp_cop_norm EQ 'YES'.
          wa_cop-cop_y = 'Yes'.
          wa_cop-cop_n = 'No'.
        ELSEIF wa_neuro-zresp_cop_norm EQ 'NO'.
          wa_cop-cop_y = 'No'.
          wa_cop-cop_n = 'Yes'.
        ENDIF.

*        wa_final-resp_abnrmfnd = wa_neuro-zresp_abnrm_fnd.
        wa_resp_abnrmfnd-resp_abnrmfnd = wa_neuro-zresp_abnrm_fnd.

        IF wa_neuro-zcard_ncpb_norm = 'YES'.
          wa_ncpb-ncpb_y = 'Yes'.
          wa_ncpb-ncpb_n = 'No'.
        ELSEIF wa_neuro-zcard_ncpb_norm = 'NO'.
          wa_ncpb-ncpb_y = 'No'.
          wa_ncpb-ncpb_n = 'Yes'.
        ENDIF.

        IF wa_neuro-zcadr_hrm_norm EQ 'YES'.
          wa_hrm-hrm_y = 'Yes'.
          wa_hrm-hrm_n = 'No'.
        ELSEIF wa_neuro-zcadr_hrm_norm EQ 'NO'.
          wa_hrm-hrm_y = 'No'.
          wa_hrm-hrm_n = 'Yes'.
        ENDIF.

        IF wa_neuro-zcard_npepi_norm EQ 'YES'.
          wa_npepi-npepi_y = 'Yes'.
          wa_npepi-npepi_n = 'No'.
        ELSEIF wa_neuro-zcard_npepi_norm EQ 'NO'.
          wa_npepi-npepi_y = 'No'.
          wa_npepi-npepi_n = 'Yes'.
        ENDIF.

*        wa_final-card_abnrmfnd = wa_neuro-zcard_abnrm_fnd.
        wa_card_abnrmfnd-card_abnrmfnd = wa_neuro-zcard_abnrm_fnd.

        IF wa_neuro-zhandedness EQ 'R'.
          wa_final-handed_right = '1'.
          wa_final-handed_left = '0'.
        ELSEIF wa_neuro-zhandedness EQ 'L'.
          wa_final-handed_right = '0'.
          wa_final-handed_left = '1'.
        ENDIF.

        wa_final-mental_state = wa_neuro-zmen_state.
        wa_final-gcs = wa_neuro-zgcs.
        wa_final-eo = wa_neuro-zeo.
        wa_final-bvr = wa_neuro-zbvr.
        wa_final-bmr = wa_neuro-zbmr.
        wa_final-head = wa_neuro-zhead.
        wa_final-speech = wa_neuro-zspeech.

        IF wa_neuro-zolfaction EQ 'R'.
          wa_final-olf_right = wa_neuro-zolfaction.
        ELSEIF wa_neuro-zolfaction EQ 'L'.
          wa_final-olf_left = wa_neuro-zolfaction.
        ENDIF.


        IF wa_neuro-zcurnival_nurve EQ 'II'.
          wa_final-visual_acuity = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'III'.
          wa_final-iii = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'IV'.
          wa_final-iii = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'V'.
          wa_final-v = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'VI'.
          wa_final-iii = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'VII'.
          wa_final-vii = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'VIII'.
          wa_final-viii = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'IX'.
          wa_final-ix = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'X'.
          wa_final-ix = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'XI'.
          wa_final-ix = wa_neuro-zcurnival_note.
        ELSEIF wa_neuro-zcurnival_nurve EQ 'XII'.
          wa_final-xii = wa_neuro-zcurnival_note.
        ENDIF.

        IF wa_neuro-zbiceps EQ 'RIGHT'.
          wa_biceps-biceps_r = 'Right'.
          wa_biceps-biceps_l = ''.
        ELSEIF wa_neuro-zbiceps EQ 'LEFT'.
          wa_biceps-biceps_r = ''.
          wa_biceps-biceps_l = 'Left'.
        ENDIF.

        IF wa_neuro-zsupinator EQ 'RIGHT'.
          wa_supinator-supinator_r = 'Right'.
        ELSEIF wa_neuro-zsupinator EQ 'LEFT'.
          wa_supinator-supinator_l = 'Left'.
        ENDIF.

        IF wa_neuro-ztriceps EQ 'RIGHT'.
          wa_triceps-triceps_r = 'Right'.
        ELSEIF wa_neuro-ztriceps EQ 'LEFT'.
          wa_triceps-triceps_l = 'Left'.
        ENDIF.

        IF wa_neuro-zknee EQ 'RIGHT'.
          wa_knee-knee_r = 'Right'.
        ELSEIF wa_neuro-zknee EQ 'LEFT'.
          wa_knee-knee_l = 'Left'.
        ENDIF.

        IF wa_neuro-zankle EQ 'RIGHT'.
          wa_ankle-ankle_r = 'Right'.
        ELSEIF wa_neuro-zankle EQ 'LEFT'.
          wa_ankle-ankle_l = 'Left'.
        ENDIF.

        IF wa_neuro-zplantar EQ 'RIGHT'.
          wa_plantar-plantar_r = 'Right'.
        ELSEIF wa_neuro-zplantar EQ 'LEFT'.
          wa_plantar-plantar_l = 'Left'.
        ENDIF.

        IF wa_neuro-zabdominal EQ 'RIGHT'.
          wa_abdominal-abdominal_r = 'Right'.
        ELSEIF wa_neuro-zabdominal EQ 'LEFT'.
          wa_abdominal-abdominal_l = 'Left'.
        ENDIF.

        wa_final-pathological = wa_neuro-zpathological.
        wa_final-coordination = wa_neuro-zcoordination.
        wa_final-spine = wa_neuro-zspine.
        wa_final-pnaa = wa_neuro-zpnaa.
        wa_final-somi = wa_neuro-zsomi.
        wa_final-muscu = wa_neuro-zmuscu.

        SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @wa_neuro-zcreatedby INTO @wa_final-signature.

        APPEND wa_nre TO it_nre.
        CLEAR: wa_nre.
        APPEND wa_coa TO it_coa.
        CLEAR: wa_coa.
        APPEND wa_cop TO it_cop.
        CLEAR: wa_cop.
        APPEND wa_ncpb TO it_ncpb.
        CLEAR: wa_ncpb.
        APPEND wa_hrm TO it_hrm.
        CLEAR: wa_hrm.
        APPEND wa_npepi TO it_npepi.
        CLEAR: wa_npepi.
        APPEND wa_biceps TO it_biceps.
        CLEAR: wa_biceps.
        APPEND wa_supinator TO it_supinator.
        CLEAR: wa_supinator.
        APPEND wa_triceps TO it_triceps.
        CLEAR: wa_triceps.
        APPEND wa_knee TO it_knee.
        CLEAR: wa_knee.
        APPEND wa_ankle TO it_ankle.
        CLEAR: wa_ankle.
        APPEND wa_plantar TO it_plantar.
        CLEAR: wa_plantar.
        APPEND wa_abdominal TO it_abdominal.
        CLEAR: wa_abdominal.
        APPEND wa_resp_abnrmfnd TO it_resp_abnrmfnd.
        CLEAR: wa_resp_abnrmfnd.
        APPEND wa_card_abnrmfnd TO it_card_abnrmfnd.
        CLEAR: wa_card_abnrmfnd.


        SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_neuro-zcreatedby INTO @DATA(user_details).
*        SELECT SINGLE * FROM zclinic_book WHERE opd_id = @wa_ophthal-opdbill INTO @DATA(cliic_booking).

        DATA(lv_docid) = |0{ user_details-doctorid }|.
        SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_docid "user_details-doctorid
        INTO @DATA(doc_details).
        wa_final-degree  = doc_details-doctordegree.
        wa_final-registration  = doc_details-doctorreg.
        wa_final-doctor_name  = doc_details-doctorname.
**********************************************************************
        SORT : it_med_pdf BY slno ASCENDING.
        DATA(note_flag) = 1.
        LOOP AT it_med_pdf INTO DATA(wa_med_pdf).
          wa_medicine-medicine_name = wa_med_pdf-medcinname.
          wa_medicine-route = wa_med_pdf-route.
          wa_medicine-dosage = wa_med_pdf-dosage.
          wa_medicine-value = wa_med_pdf-value.
          wa_medicine-duration = wa_med_pdf-duration.
          wa_medicine-when = wa_med_pdf-zwhen.
          IF wa_med_pdf-note IS NOT INITIAL.
            IF note_flag = 1.
              wa_note-notetxt = 'NOTE :'.
              note_flag += 1.
            ENDIF.
            CONCATENATE wa_med_pdf-medcinname ':' wa_med_pdf-note INTO wa_note-notevalue SEPARATED BY space.
            APPEND wa_note TO it_note.
            CLEAR:  wa_note.
          ENDIF.
          APPEND wa_medicine TO it_medicine.
          CLEAR: wa_medicine.

        ENDLOOP.

        MOVE-CORRESPONDING it_nre TO wa_final-nre.
        MOVE-CORRESPONDING it_coa TO wa_final-coa.
        MOVE-CORRESPONDING it_cop TO wa_final-cop.
        MOVE-CORRESPONDING it_ncpb TO wa_final-ncpb.
        MOVE-CORRESPONDING it_hrm TO wa_final-hrm.
        MOVE-CORRESPONDING it_npepi TO wa_final-npepi.
        MOVE-CORRESPONDING it_biceps TO wa_final-biceps.
        MOVE-CORRESPONDING it_supinator TO wa_final-supinator.
        MOVE-CORRESPONDING it_triceps TO wa_final-triceps.
        MOVE-CORRESPONDING it_knee TO wa_final-knee.
        MOVE-CORRESPONDING it_ankle TO wa_final-ankle.
        MOVE-CORRESPONDING it_plantar TO wa_final-plantar.
        MOVE-CORRESPONDING it_abdominal TO wa_final-abdominal.
        MOVE-CORRESPONDING it_resp_abnrmfnd TO wa_final-resp_abnrmfnd.
        MOVE-CORRESPONDING it_card_abnrmfnd TO wa_final-card_abnrmfnd.
        MOVE-CORRESPONDING it_medicine TO wa_final-medicine.
        MOVE-CORRESPONDING it_note TO wa_final-note.

        DATA(lo_xml_conv) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        CALL TRANSFORMATION zopd_neurosurgery_trans SOURCE root = wa_final  RESULT XML lo_xml_conv.


        http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
                                     ( name = 'x-csrf-token' value = 'fetch' )
*(  name = 'DataServiceVer7sion' value = '2.0' )
                                     ).
        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination_rcpt) =
              cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

            DATA(lo_web_http_client_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_rcpt ) .

            "adding headers
            DATA(lo_web_http_request_rcpt) = lo_web_http_client_rcpt->get_http_request( ).
            lo_web_http_request_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
            (  name = 'Accept' value = 'application/json' )
            (  name = 'token_type' value = 'bearer' )
             ) ).


            " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
            lo_web_http_client_rcpt->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
            i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).


            DATA(http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>post ).  "--> works
            DATA(http_status_code_rcpt) = http_response_rcpt->get_status( ).
            DATA(x_csrf_token_rcpt) =  http_response_rcpt->get_header_field( 'x-csrf-token' ).


            DATA(cookies_rcpt) = http_response_rcpt->get_cookies(  ).
            DATA(http_response_body_rcpt) =  http_response_rcpt->get_text( ).

            http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                  ( name = 'x-csrf-token' value =  x_csrf_token_rcpt )
                                  ).
            LOOP AT cookies_rcpt ASSIGNING FIELD-SYMBOL(<fs_cookies_rcpt>).
              lo_web_http_client_rcpt->get_http_request(  )->set_cookie( i_name = <fs_cookies_rcpt>-name i_path = <fs_cookies_rcpt>-path i_value = <fs_cookies_rcpt>-value
                                                          i_domain = <fs_cookies_rcpt>-domain i_expires = <fs_cookies_rcpt>-expires i_secure = <fs_cookies_rcpt>-secure ).
            ENDLOOP.
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).

            "set request method and execute request
            DATA(lo_web_http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>get ).
            DATA(bearer_rcpt) = lo_web_http_response_rcpt->get_header_field( 'access_token' ).
            DATA(lv_response_rcpt) = lo_web_http_response_rcpt->get_text( ).
            DATA(lv_header_rcpt) = lo_web_http_response_rcpt->get_header_field( i_name = 'access_token' ).

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        SPLIT lv_response_rcpt AT ',' INTO TABLE DATA(itab_rcpt).

        LOOP AT itab_rcpt INTO DATA(ls_tab_rcpt).

          IF sy-tabix EQ 1.
            SHIFT ls_tab_rcpt BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
            DATA(w_len_rcpt) = strlen( ls_tab_rcpt ).
            w_len_rcpt = w_len_rcpt - 1.
*        subtract 1 from W_LEN.
            DATA(lv_token_rcpt) = ls_tab_rcpt+0(w_len_rcpt).
*        DATA(Bearer_token) = 'Bearer' <token>
            CONCATENATE 'Bearer' lv_token_rcpt INTO DATA(bearer_token_rcpt) SEPARATED BY space.

          ENDIF.

        ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

* Start Changes by Ishani Jana

        " Prepare form name based on location
        DATA(lv_form_name) = COND string( WHEN wa_patient-zloc_detl = 'KOLKATA'
                                           THEN 'neurosurgery'
                                          WHEN wa_patient-zloc_detl = 'SILIGURI'
                                           THEN 'ZSL_NEUROSURGERY' ).

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana
        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination2_rcpt) = cl_http_destination_provider=>create_by_url( lv_endpoint1 ).              " Added by Ishani Jana
*              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/neurosurgery' ).

            CLEAR lv_endpoint1.

            "create HTTP client by destination
            DATA(lo_web_http_client2_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_rcpt ) .

            "adding headers
            DATA(lo_web_http_request2_rcpt) = lo_web_http_client2_rcpt->get_http_request( ).
            lo_web_http_request2_rcpt->set_header_fields( VALUE #(
(  name = if_web_http_header=>authorization value = bearer_token_rcpt )
(  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
(  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
(  name = 'DataServiceVersion' value = '2.0' )
(  name = if_web_http_header=>accept value = 'application/json' )
) ).

            "set request method and execute request
            DATA(lo_web_http_response2_rcpt) = lo_web_http_client2_rcpt->execute( if_web_http_client=>get ).
            DATA(lv_response2_rcpt) = lo_web_http_response2_rcpt->get_text( ).


            DATA lr_data_rcpt TYPE REF TO data.
            lr_data_rcpt = /ui2/cl_json=>generate(
              json        = lv_response2_rcpt
              pretty_name = /ui2/cl_json=>pretty_mode-camel_case
            ).
            IF lr_data_rcpt IS BOUND.
              ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).
              __json2abap(
                EXPORTING
                  ir_input_data = <data_rcpt>
                CHANGING
                  cr_abap_data  = rs_form
              ).

            ENDIF.
          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.


        TRY.

            DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.     " Added by Ishani Jana

            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination3_rcpt) = cl_http_destination_provider=>create_by_url( lv_endpoint2 ).   " Added by Ishani Jana
*              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/neurosurgery/templates/neurosurgery' ).

            CLEAR lv_endpoint2.

            "create HTTP client by destination
            DATA(lo_web_http_client3_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_rcpt ) .

            "adding headers
            DATA(lo_web_http_request3_rcpt) = lo_web_http_client3_rcpt->get_http_request( ).
            lo_web_http_request3_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = bearer_token_rcpt )
(  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
(  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
(  name = 'DataServiceVersion' value = '2.0' )
(  name = 'Accept' value = 'application/json' )
(  name = 'Content-Type' value = 'application/json' )
) ).

            TRY.
              lo_web_http_request3_rcpt->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
              CATCH  cx_web_message_error   INTO DATA(lx_msg_error_rcpt).

            ENDTRY.
            "set request method and execute request
            TRY.
                DATA(lo_web_http_response3_rcpt) = lo_web_http_client3_rcpt->execute( if_web_http_client=>get ).
              CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_rcpt).

            ENDTRY.
            DATA(lv_response3_rcpt) = lo_web_http_response3_rcpt->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        DATA lr_data2_rcpt TYPE REF TO data.
        lr_data2_rcpt = /ui2/cl_json=>generate(
          json        = lv_response3_rcpt
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data2_rcpt IS BOUND.
          ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).
          __json2abap(
            EXPORTING
              ir_input_data = <data2_rcpt>
            CHANGING
              cr_abap_data  = rs_template
          ).
        ENDIF.

        DATA(ls_output) = lo_xml_conv->get_output(  ).

        TRY.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
*               iv_pq_name      = 'PRINT_QUEUE'
                iv_xml_data     = ls_output
                iv_xdp_layout   = rs_template-xdp_template
                is_options      = VALUE #(
                trace_level = 2 "Use 0 in production environment
                )
              IMPORTING
                ev_trace_string = DATA(lv_trace)
                ev_pdf          = DATA(lv_pdf)
            ).

          CATCH cx_fp_ads_util.
            "handle exception
        ENDTRY.

        wa_neuro-attachment = lv_pdf.
        wa_neuro-mimetype = 'APPLICATION/PDF'.

        CONCATENATE wa_neuro-opdbill '.PDF' INTO wa_neuro-filename.

        MODIFY lt_neurosurgery_pdf FROM wa_neuro TRANSPORTING attachment mimetype filename WHERE zuid EQ wa_neuro-zuid.

        MODIFY ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
        ENTITY zopd_i_neurosurgery
        UPDATE FIELDS ( attachment mimetype filename )
        WITH CORRESPONDING #( lt_neurosurgery_pdf )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).

      ENDIF.
    ENDLOOP.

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

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuid FROM zneurs_pres_medd
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opdbill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_s TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zneurs_pres_med
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        IF lt_tab IS NOT INITIAL.
          ls_item-slno = lv_itemno.
        ELSE.
          lv_s = lv_s + 1.
          ls_item-slno = lv_s.
        ENDIF.



        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_neurosurgery_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NEUROSUR'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

    IF  requested_authorizations-%update = if_abap_behv=>mk-on.
      IF ls_auth-updateflag = abap_true.
        result-%update =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%update =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

    IF requested_authorizations-%action-neuro = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-neuro =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-neuro =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

  ENDMETHOD.

  METHOD fetchpreviousdata.

    READ ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
    ENTITY zopd_i_neurosurgery
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(lt_run).

    LOOP AT lt_run INTO DATA(wa_run).

      IF wa_run-predata = 'Yes'.

        SELECT SINGLE patient_id FROM zopd_bill
        WHERE opd_bill = @wa_run-opdbill
        INTO @DATA(it_pat).

        SELECT * FROM zneurosurg_pres
        WHERE patientid = @it_pat
        INTO TABLE @DATA(it_head).

        SORT it_head BY zcreatedat DESCENDING.

        READ TABLE it_head INDEX 1 INTO DATA(ls_head).


        MODIFY ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
              ENTITY zopd_i_neurosurgery
              UPDATE FIELDS ( chief_comp hist_prest_illness painscreening painscore painmanage med_hist fam_hist
                              soc_hist curr_med znutri_good zappearance zcard_ncpb_norm zcadr_hrm_norm  zcard_npepi_norm
                              zcard_abnrm_fnd zresp_nre_norm zresp_coa_norm zresp_cop_norm zresp_abnrm_fnd zhandedness
                              zosef zmen_state zgcs zeo zbvr zbmr zhead zspeech zolfaction zcurnival_nurve zcurnival_note
                              zbiceps zsupinator ztriceps zknee zankle zplantar zabdominal zpathological zcoordination zspine
                              zpnaa zsomi zmuscu diagnosis investigation med_advice hospitalization elos remarks allergy
                              others fdate )

              WITH VALUE #( ( %key      = wa_run-%key
                              %is_draft = wa_run-%is_draft

                              chief_comp         = ls_head-chief_comp
                              hist_prest_illness = ls_head-hist_prest_illness
                              painscreening      = ls_head-painscreening
                              painscore          = ls_head-painscore
                              painmanage         = ls_head-painmanage
                              med_hist           = ls_head-med_hist
                              fam_hist           = ls_head-fam_hist
                              soc_hist           = ls_head-soc_hist
                              curr_med           = ls_head-curr_med
                              znutri_good        = ls_head-znutri_good
                              zappearance        = ls_head-zappearance
                              zcard_ncpb_norm    = ls_head-zcard_ncpb_norm
                              zcadr_hrm_norm     = ls_head-zcadr_hrm_norm
                              zcard_npepi_norm   = ls_head-zcard_npepi_norm
                              zcard_abnrm_fnd    = ls_head-zcard_abnrm_fnd
                              zresp_nre_norm     = ls_head-zresp_nre_norm
                              zresp_coa_norm     = ls_head-zresp_coa_norm
                              zresp_cop_norm     = ls_head-zresp_cop_norm
                              zresp_abnrm_fnd    = ls_head-zresp_abnrm_fnd
                              zhandedness        = ls_head-zhandedness
                              zosef              = ls_head-zosef
                              zmen_state         = ls_head-zmen_state
                              zgcs               = ls_head-zgcs
                              zeo                = ls_head-zeo
                              zbvr               = ls_head-zbvr
                              zbmr               = ls_head-zbmr
                              zhead              = ls_head-zhead
                              zspeech            = ls_head-zspeech
                              zolfaction         = ls_head-zolfaction
                              zcurnival_nurve    = ls_head-zcurnival_nurve
                              zcurnival_note     = ls_head-zcurnival_note
                              zbiceps            = ls_head-zbiceps
                              zsupinator         = ls_head-zsupinator
                              ztriceps           = ls_head-ztriceps
                              zknee              = ls_head-zknee
                              zankle             = ls_head-zankle
                              zplantar           = ls_head-zplantar
                              zabdominal         = ls_head-zabdominal
                              zpathological      = ls_head-zpathological
                              zcoordination      = ls_head-zcoordination
                              zspine             = ls_head-zspine
                              zpnaa              = ls_head-zpnaa
                              zsomi              = ls_head-zsomi
                              zmuscu             = ls_head-zmuscu
                              diagnosis          = ls_head-diagnosis
                              investigation      = ls_head-investigation
                              med_advice         = ls_head-med_advice
                              hospitalization    = ls_head-hospitalization
                              elos               = ls_head-elos
                              remarks            = ls_head-remarks
                              allergy            = ls_head-allergy
                              others             = ls_head-others
                              fdate              = ls_head-fdate


                               %control  = VALUE #(

                             chief_comp         = if_abap_behv=>mk-on
                             hist_prest_illness = if_abap_behv=>mk-on
                             painscreening      = if_abap_behv=>mk-on
                             painscore          = if_abap_behv=>mk-on
                             painmanage         = if_abap_behv=>mk-on
                             med_hist           = if_abap_behv=>mk-on
                             fam_hist           = if_abap_behv=>mk-on
                             soc_hist           = if_abap_behv=>mk-on
                             curr_med           = if_abap_behv=>mk-on
                             znutri_good        = if_abap_behv=>mk-on
                             zappearance        = if_abap_behv=>mk-on
                             zcard_ncpb_norm    = if_abap_behv=>mk-on
                             zcadr_hrm_norm     = if_abap_behv=>mk-on
                             zcard_npepi_norm   = if_abap_behv=>mk-on
                             zcard_abnrm_fnd    = if_abap_behv=>mk-on
                             zresp_nre_norm     = if_abap_behv=>mk-on
                             zresp_coa_norm     = if_abap_behv=>mk-on
                             zresp_cop_norm     = if_abap_behv=>mk-on
                             zresp_abnrm_fnd    = if_abap_behv=>mk-on
                             zhandedness        = if_abap_behv=>mk-on
                             zosef              = if_abap_behv=>mk-on
                             zmen_state         = if_abap_behv=>mk-on
                             zgcs               = if_abap_behv=>mk-on
                             zeo                = if_abap_behv=>mk-on
                             zbvr               = if_abap_behv=>mk-on
                             zbmr               = if_abap_behv=>mk-on
                             zhead              = if_abap_behv=>mk-on
                             zspeech            = if_abap_behv=>mk-on
                             zolfaction         = if_abap_behv=>mk-on
                             zcurnival_nurve    = if_abap_behv=>mk-on
                             zcurnival_note     = if_abap_behv=>mk-on
                             zbiceps            = if_abap_behv=>mk-on
                             zsupinator         = if_abap_behv=>mk-on
                             ztriceps           = if_abap_behv=>mk-on
                             zknee              = if_abap_behv=>mk-on
                             zankle             = if_abap_behv=>mk-on
                             zplantar           = if_abap_behv=>mk-on
                             zabdominal         = if_abap_behv=>mk-on
                             zpathological      = if_abap_behv=>mk-on
                             zcoordination      = if_abap_behv=>mk-on
                             zspine             = if_abap_behv=>mk-on
                             zpnaa              = if_abap_behv=>mk-on
                             zsomi              = if_abap_behv=>mk-on
                             zmuscu             = if_abap_behv=>mk-on
                             diagnosis          = if_abap_behv=>mk-on
                             investigation      = if_abap_behv=>mk-on
                             med_advice         = if_abap_behv=>mk-on
                             hospitalization    = if_abap_behv=>mk-on
                             elos               = if_abap_behv=>mk-on
                             remarks            = if_abap_behv=>mk-on
                             allergy            = if_abap_behv=>mk-on
                             others             = if_abap_behv=>mk-on
                             fdate              = if_abap_behv=>mk-on

                              ) ) ).


* child
        READ ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
        ENTITY zopd_i_neurosurgery BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).

        SELECT * FROM zneurs_pres_med
        WHERE opd_bill = @ls_head-opdbill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.


        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuid       = wa_run-zuid.
          ls_child-opdbill    = wa_run-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          ls_child-medcinname = ls_item-medcinname.
          APPEND ls_child TO lt_child.

          CLEAR: ls_child,ls_item.
        ENDLOOP.



        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zopd_i_neurosurgery IN LOCAL MODE
          ENTITY zopd_i_neurosurgery
            CREATE BY \_med
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_child
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_run-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        medcinname = ls_c-medcinname
                        route      = ls_c-route
                        dosage     = ls_c-dosage
                        value      = ls_c-value
                        duration   = ls_c-duration
                        zwhen      = ls_c-zwhen
                        note       = ls_c-note
                        %control = VALUE #(
                          medcinname = if_abap_behv=>mk-on
                          route      = if_abap_behv=>mk-on
                          dosage     = if_abap_behv=>mk-on
                          value      = if_abap_behv=>mk-on
                          duration   = if_abap_behv=>mk-on
                          zwhen      = if_abap_behv=>mk-on
                          note       = if_abap_behv=>mk-on
                        )
                      )
                    )
                  )
              )
          REPORTED DATA(it_reported)
          FAILED DATA(it_failed)
          MAPPED DATA(it_mapped).






      ENDIF.
    ENDLOOP.



  ENDMETHOD.

ENDCLASS.
