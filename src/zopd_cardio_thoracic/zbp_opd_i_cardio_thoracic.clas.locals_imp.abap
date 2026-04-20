CLASS lhc_zopd_i_card_thora_medicine DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zopd_i_card_thora_medicine~mandatory_field_check.

ENDCLASS.

CLASS lhc_zopd_i_card_thora_medicine IMPLEMENTATION.

  METHOD mandatory_field_check.
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zopd_i_card_thora_medicine.
*    DATA reported_patient LIKE LINE OF reported-zopd_i_card_thora_medicine.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
*    ENTITY zopd_i_card_thora_medicine
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zopd_i_card_thora_medicine
*                FROM VALUE #( ( %key = entity-%key  ) )
*                REQUEST permission_request
*                RESULT DATA(permission_result)
*                FAILED DATA(failed_permission_result)
*                REPORTED DATA(reported_permission_result).
*
*      LOOP AT components_permission_request INTO component_permission_request.
*
*        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
*        "So we have to retrieve the information for the current entity
*        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure
*
*        IF ( permission_result-instances[ KEY entity opd_bill = entity-opd_bill zuuid = entity-zuuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zopd_i_card_thora_medicine.
*
*          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
*          "add the value via assigning value to the field of a structure
*
*          CLEAR reported_patient.
*          reported_patient-%tky = entity-%tky.
*          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
*          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
*          DATA(error_lable) = CONV string( '' ).
*          TRY.
*              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
*            CATCH cx_root.
*              error_lable = error_name.
*          ENDTRY.
*          reported_patient-%msg = new_message_with_text(
*                                                           severity = if_abap_behv_message=>severity-error
*                                                           text       = |Mandatory field { error_lable } is Empty| ).
**        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
*
*          APPEND reported_patient  TO reported-zopd_i_card_thora_medicine.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zopd_i_cardio_thoracic DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

*    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
*      IMPORTING keys REQUEST requested_authorizations FOR zopd_i_cardio_thoracic RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zopd_i_cardio_thoracic RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zopd_i_cardio_thoracic RESULT result.
    METHODS cardio_thoracic FOR MODIFY
      IMPORTING keys FOR ACTION zopd_i_cardio_thoracic~cardio_thoracic RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_cardio_thoracic~setpredefined_data.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zopd_i_cardio_thoracic\_child.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
  IMPORTING REQUEST requested_authorizations FOR zopd_i_cardio_thoracic RESULT result.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_cardio_thoracic~fetchpreviousdata.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zopd_i_cardio_thoracic~mandatory_field_check.

    METHODS:
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.


ENDCLASS.

CLASS lhc_zopd_i_cardio_thoracic IMPLEMENTATION.



  METHOD get_instance_features.

    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
  ENTITY zopd_i_cardio_thoracic
  ALL  FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(lt_cardio_thorac).

    LOOP AT lt_cardio_thorac ASSIGNING FIELD-SYMBOL(<fs_cardio_thorac>).
      APPEND VALUE #( %tky = <fs_cardio_thorac>-%tky

*              %field-zpainscore = COND #( WHEN <fs_cardio_thorac>-zpainscrn = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*              %field-ztreatextmlen = COND #( WHEN <fs_cardio_thorac>-ztreathosp = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-patientname = COND #( WHEN <fs_cardio_thorac>-patientname IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-patientid = COND #( WHEN <fs_cardio_thorac>-patientid IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-gender = COND #( WHEN <fs_cardio_thorac>-gender IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zage = COND #( WHEN <fs_cardio_thorac>-zage IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zageunit = COND #( WHEN <fs_cardio_thorac>-zageunit IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-payername = COND #( WHEN <fs_cardio_thorac>-payername IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
               %field-visitdate = COND #( WHEN <fs_cardio_thorac>-visitdate IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
               %field-doctorname = COND #( WHEN <fs_cardio_thorac>-doctorname IS NOT INITIAL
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
    WHERE appname = 'THORACIC'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
    ENTITY zopd_i_cardio_thoracic ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_card).
    LOOP AT  lt_card INTO DATA(ls_card).

      APPEND VALUE #(
    %tky = ls_card-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-cardio_thoracic  = COND #( WHEN ls_card-%is_draft = if_abap_behv=>mk-off OR ls_auth_seritem-readflag IS NOT INITIAL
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

  METHOD cardio_thoracic.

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
    TYPES: BEGIN OF ty_poh,
             poh_nrm   TYPE c LENGTH 3,
             poh_abnrm TYPE c LENGTH 3,
           END OF ty_poh.
    TYPES: BEGIN OF ty_aoh,
             aoh_nrm   TYPE c LENGTH 3,
             aoh_abnrm TYPE c LENGTH 3,
           END OF ty_aoh.

    TYPES: BEGIN OF ty_mobp,
             mobp_nrm   TYPE c LENGTH 3,
             mobp_abnrm TYPE c LENGTH 3,
           END OF ty_mobp.

    TYPES: BEGIN OF ty_ca,
             ca_nrm   TYPE c LENGTH 3,
             ca_abnrm TYPE c LENGTH 3,
           END OF ty_ca.

    TYPES: BEGIN OF ty_aba,
             aa_nrm   TYPE c LENGTH 3,
             aa_abnrm TYPE c LENGTH 3,
           END OF ty_aba.

    TYPES: BEGIN OF ty_fa,
             fa_nrm   TYPE c LENGTH 3,
             fa_abnrm TYPE c LENGTH 3,
           END OF ty_fa.

    TYPES: BEGIN OF ty_pp,
             pp_nrm   TYPE c LENGTH 3,
             pp_abnrm TYPE c LENGTH 3,
           END OF ty_pp.

    TYPES: BEGIN OF ty_eop,
             eopeav_nrm   TYPE c LENGTH 3,
             eopeav_abnrm TYPE c LENGTH 3,
           END OF ty_eop.

    TYPES: BEGIN OF ty_aore,
             aore_nrm   TYPE c LENGTH 3,
             aore_abnrm TYPE c LENGTH 3,
           END OF ty_aore.

    TYPES: BEGIN OF ty_aol,
             aol_nrm   TYPE c LENGTH 3,
             aol_abnrm TYPE c LENGTH 3,
           END OF ty_aol.
    TYPES : BEGIN OF ty_abswom,
              abswom_nrm   TYPE c LENGTH 3,
              abswom_abnrm TYPE c LENGTH 3,
            END OF ty_abswom.

    TYPES: BEGIN OF ty_nh,
             nh_nrm   TYPE c LENGTH 3,
             nh_abnrm TYPE c LENGTH 3,
           END OF ty_nh.

    TYPES : BEGIN OF ty_gn,
              gn_nrm   TYPE c LENGTH 3,
              gn_abnrm TYPE c LENGTH 3,
            END OF ty_gn.

    TYPES: BEGIN OF ty_bamsi,
             bamsi_nrm   TYPE c LENGTH 3,
             bamsi_abnrm TYPE c LENGTH 3,
           END OF ty_bamsi.

    TYPES: BEGIN OF ty_otpp,
             otpp_nrm   TYPE c LENGTH 3,
             otpp_abnrm TYPE c LENGTH 3,
           END OF ty_otpp.

    TYPES: BEGIN OF ty_mae,
             mae_nrm   TYPE c LENGTH 3,
             mae_abnrm TYPE c LENGTH 3,
           END OF ty_mae.

    TYPES: BEGIN OF ty_cardio_abnrm,
             cardio_abnrm TYPE c LENGTH 500,
           END OF ty_cardio_abnrm.

    TYPES: BEGIN OF ty_resp_abnrm,
             resp_abnrm TYPE c LENGTH 500,
           END OF ty_resp_abnrm.

    TYPES: BEGIN OF ty_gastro_abnrm,
             gastro_abnrm TYPE c LENGTH 500,
           END OF ty_gastro_abnrm.

    TYPES: BEGIN OF ty_neuro_abnrm,
             neuro_abnrm TYPE c LENGTH 500,
           END OF ty_neuro_abnrm.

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
    DATA: it_poh          TYPE STANDARD TABLE OF ty_poh,
          wa_poh          TYPE ty_poh,
          it_aoh          TYPE STANDARD TABLE OF ty_aoh,
          wa_aoh          TYPE ty_aoh,
          it_mobp         TYPE STANDARD TABLE OF ty_mobp,
          wa_mobp         TYPE ty_mobp,
          it_ca           TYPE STANDARD TABLE OF ty_ca,
          wa_ca           TYPE ty_ca,
          it_aba          TYPE STANDARD TABLE OF ty_aba,
          wa_aba          TYPE ty_aba,
          it_fa           TYPE STANDARD TABLE OF ty_fa,
          wa_fa           TYPE ty_fa,
          it_pp           TYPE STANDARD TABLE OF ty_pp,
          wa_pp           TYPE ty_pp,
          it_eop          TYPE STANDARD TABLE OF ty_eop,
          wa_eop          TYPE ty_eop,
          it_aore         TYPE STANDARD TABLE OF ty_aore,
          wa_aore         TYPE ty_aore,
          it_aol          TYPE STANDARD TABLE OF ty_aol,
          wa_aol          TYPE ty_aol,
          it_abswom       TYPE STANDARD TABLE OF ty_abswom,
          wa_abswom       TYPE ty_abswom,
          it_nh           TYPE STANDARD TABLE OF ty_nh,
          wa_nh           TYPE ty_nh,
          it_gn           TYPE STANDARD TABLE OF ty_gn,
          wa_gn           TYPE ty_gn,
          it_bamsi        TYPE STANDARD TABLE OF ty_bamsi,
          wa_bamsi        TYPE ty_bamsi,
          it_otpp         TYPE STANDARD TABLE OF ty_otpp,
          wa_otpp         TYPE ty_otpp,
          it_mae          TYPE STANDARD TABLE OF ty_mae,
          wa_mae          TYPE ty_mae,
          it_cardio_abnrm TYPE STANDARD TABLE OF ty_cardio_abnrm,
          wa_cardio_abnrm TYPE ty_cardio_abnrm,
          it_resp_abnrm   TYPE STANDARD TABLE OF ty_resp_abnrm,
          wa_resp_abnrm   TYPE ty_resp_abnrm,
          it_gastro_abnrm TYPE STANDARD TABLE OF ty_gastro_abnrm,
          wa_gastro_abnrm TYPE ty_gastro_abnrm,
          it_neuro_abnrm  TYPE STANDARD TABLE OF ty_neuro_abnrm,
          wa_neuro_abnrm  TYPE ty_neuro_abnrm,
          it_medicine     TYPE STANDARD TABLE OF ty_medicine,
          wa_medicine     TYPE ty_medicine.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.
    TYPES: BEGIN OF ty_cardio,
             opd_bill          TYPE zopd_no,
             patname           TYPE string,
             uhid              TYPE zpatient_id,
             gender            TYPE zgender,
             pat_age           TYPE c LENGTH 30,
             payername         TYPE c LENGTH 100,
             doc_name          TYPE zext_doctor,
             bill_date         TYPE datum,
             vist_date         TYPE datum,
             chief_comp        TYPE c LENGTH 1000,
             his_prest_illness TYPE c LENGTH 1000,
             allergy           TYPE c LENGTH 1000,
             nopain            TYPE  c LENGTH 1,
             pain              TYPE c LENGTH 1,
             pain_score        TYPE zpain_score,
             pmd_no            TYPE c LENGTH 1,
             pmd_yes           TYPE c LENGTH 1,
             past_medi         TYPE c LENGTH 1000,
             family_hist       TYPE c LENGTH 1000,
             social_hist       TYPE c LENGTH 1000,
             current_medi      TYPE c LENGTH 1000,
             sitting_blood     TYPE zphy_sbp,
             supine_blood      TYPE zphy_sbp,
             pulse_rate        TYPE zphy_sbp,
             respiration       TYPE  zphy_sbp,
             temperature       TYPE zphy_sbp,
             height            TYPE zphy_sbp,
             weight            TYPE zphy_sbp,
             development       TYPE zgap_deve,
             nutrition         TYPE zgap_deve,
             others            TYPE zgap_deve,
             pdfd              TYPE c LENGTH 1000,
             inv_plan          TYPE c LENGTH 1000,
             hr_yes            TYPE c LENGTH 1,
             hr_no             TYPE c LENGTH 1,
             remarks           TYPE c LENGTH 1000,
             if_other          TYPE c LENGTH 1000,
             flw_date          TYPE datum,
             elos              TYPE  c LENGTH 1000,
             doctor_name       TYPE c LENGTH 120,
             degree            TYPE c LENGTH 120,
             registration      TYPE c LENGTH 120,
             signature         TYPE zattach,
             curr_date         TYPE datum,
             curr_time         TYPE uzeit,
             poh               TYPE STANDARD TABLE OF ty_poh WITH NON-UNIQUE DEFAULT KEY,
             aoh               TYPE STANDARD TABLE OF ty_aoh WITH NON-UNIQUE DEFAULT KEY,
             mobp              TYPE STANDARD TABLE OF ty_mobp WITH NON-UNIQUE DEFAULT KEY,
             ca                TYPE STANDARD TABLE OF ty_ca WITH NON-UNIQUE DEFAULT KEY,
             aba               TYPE STANDARD TABLE OF ty_aba WITH NON-UNIQUE DEFAULT KEY,
             fa                TYPE STANDARD TABLE OF ty_fa WITH NON-UNIQUE DEFAULT KEY,
             pp                TYPE STANDARD TABLE OF ty_pp WITH NON-UNIQUE DEFAULT KEY,
             eop               TYPE STANDARD TABLE OF ty_eop WITH NON-UNIQUE DEFAULT KEY,
             aore              TYPE STANDARD TABLE OF ty_aore WITH NON-UNIQUE DEFAULT KEY,
             aol               TYPE STANDARD TABLE OF ty_aol WITH NON-UNIQUE DEFAULT KEY,
             abswom            TYPE STANDARD TABLE OF ty_abswom WITH NON-UNIQUE DEFAULT KEY,
             nh                TYPE STANDARD TABLE OF ty_nh WITH NON-UNIQUE DEFAULT KEY,
             gn                TYPE STANDARD TABLE OF ty_gn WITH NON-UNIQUE DEFAULT KEY,
             bamsi             TYPE STANDARD TABLE OF ty_bamsi WITH NON-UNIQUE DEFAULT KEY,
             otpp              TYPE STANDARD TABLE OF ty_otpp WITH NON-UNIQUE DEFAULT KEY,
             mae               TYPE STANDARD TABLE OF ty_mae WITH NON-UNIQUE DEFAULT KEY,
             cardio_abnrm      TYPE STANDARD TABLE OF ty_cardio_abnrm WITH NON-UNIQUE DEFAULT KEY,
             resp_abnrm        TYPE STANDARD TABLE OF ty_resp_abnrm WITH NON-UNIQUE DEFAULT KEY,
             gastro_abnrm      TYPE STANDARD TABLE OF ty_gastro_abnrm WITH NON-UNIQUE DEFAULT KEY,
             neuro_abnrm       TYPE STANDARD TABLE OF ty_neuro_abnrm WITH NON-UNIQUE DEFAULT KEY,
             medicine          TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             note              TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_cardio.

    DATA: wa_final TYPE ty_cardio.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
    ENTITY zopd_i_cardio_thoracic
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(lt_cardio_thoracic_pdf).
    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
    ENTITY zopd_i_cardio_thoracic BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_med_pdf).

    LOOP AT lt_cardio_thoracic_pdf INTO DATA(wa_cardio_thoracic).

      SELECT SINGLE * FROM zopd_card_thaor WHERE zuuid EQ @wa_cardio_thoracic-zuuid INTO @DATA(temp_card).
      IF sy-subrc EQ 0.

        wa_final-opd_bill  = wa_cardio_thoracic-opdbill.
        wa_final-uhid      = wa_cardio_thoracic-patientid.
*        wa_final-patname   = wa_cardio_thoracic-patientname.
        wa_final-gender    = wa_cardio_thoracic-gender.
        wa_final-payername = wa_cardio_thoracic-payername.
        SELECT SINGLE * FROM zclinic_book WHERE opd_id EQ @wa_cardio_thoracic-opdbill INTO @DATA(ls_opd_it).
        SELECT SINGLE * FROM zopd_bill WHERE opd_bill EQ @wa_cardio_thoracic-opdbill INTO @DATA(ls_opd_bill).

        wa_final-doc_name = ls_opd_it-docname.


        wa_final-bill_date = ls_opd_bill-zdate.
        wa_final-vist_date = ls_opd_bill-zdate.

        SELECT SINGLE * FROM zpatient_reg WHERE customerid = @wa_cardio_thoracic-patientid INTO @DATA(wa_patient).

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

        wa_final-chief_comp = wa_cardio_thoracic-zchiefcomp.
        wa_final-his_prest_illness = wa_cardio_thoracic-zhistprstill.
        wa_final-allergy = wa_cardio_thoracic-zallergy.

        IF wa_cardio_thoracic-zpainscrn EQ 'YES'.
          wa_final-nopain = '0'.
          wa_final-pain = '1'.
        ELSEIF wa_cardio_thoracic-zpainscrn EQ 'NO'.
          wa_final-nopain = '1'.
          wa_final-pain = '0'.
        ENDIF.

        wa_final-pain_score = wa_cardio_thoracic-zpainscore.

        IF wa_cardio_thoracic-zpainmngt EQ 'YES'.
          wa_final-pmd_yes = '1'.
          wa_final-pmd_no = '0'.
        ELSEIF wa_cardio_thoracic-zpainmngt EQ 'NO'.
          wa_final-pmd_yes = '0'.
          wa_final-pmd_no = '1'.
        ENDIF.

        wa_final-past_medi = wa_cardio_thoracic-zpastmedhist.
        wa_final-family_hist = wa_cardio_thoracic-zfamilyhist.
        wa_final-social_hist = wa_cardio_thoracic-zsocialhist.
        wa_final-current_medi = wa_cardio_thoracic-zcurrmedi.
        wa_final-sitting_blood = wa_cardio_thoracic-zphysbp.
        wa_final-supine_blood = wa_cardio_thoracic-zphysubp.
        wa_final-pulse_rate = wa_cardio_thoracic-zphyprr.
        wa_final-respiration = wa_cardio_thoracic-zphyres.
        wa_final-temperature = wa_cardio_thoracic-zphytemp.
        wa_final-height = wa_cardio_thoracic-zphyht.
        wa_final-weight = wa_cardio_thoracic-zphywt.
        wa_final-development = wa_cardio_thoracic-zgapdeve.
        wa_final-nutrition = wa_cardio_thoracic-zgapnutri.
        wa_final-others = wa_cardio_thoracic-zgapothers.
        wa_cardio_abnrm-cardio_abnrm = wa_cardio_thoracic-zcardabnrmfnd.
*        wa_final-resp_abnrm = wa_cardio_thoracic-zrespabnrmfnd.
        wa_resp_abnrm-resp_abnrm = wa_cardio_thoracic-zrespabnrmfnd.
        wa_final-pdfd = wa_cardio_thoracic-zprodia.
*        wa_final-medi_adv = wa_cardio_thoracic-ztreatmlt.
        wa_final-inv_plan = wa_cardio_thoracic-ztreatinvpln.
        wa_final-remarks = wa_cardio_thoracic-remarks.
        wa_final-if_other = wa_cardio_thoracic-ifother.
        wa_final-flw_date = wa_cardio_thoracic-followdate.
*        wa_final-gastro_abnrm = wa_cardio_thoracic-zgasabnrmfnd.
        wa_gastro_abnrm-gastro_abnrm = wa_cardio_thoracic-zgasabnrmfnd.
*        wa_final-neuro_abnrm = wa_cardio_thoracic-zneuabnrmfnd.
        wa_neuro_abnrm-neuro_abnrm = wa_cardio_thoracic-zneuabnrmfnd.

        SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @wa_cardio_thoracic-zcreatedby INTO @wa_final-signature.

        IF wa_cardio_thoracic-ztreathosp EQ 'YES'.
          wa_final-hr_no = '0'.
          wa_final-hr_yes = '1'.
        ELSEIF wa_cardio_thoracic-ztreathosp EQ 'NO'.
          wa_final-hr_no = '1'.
          wa_final-hr_yes = '0'.
        ENDIF.

        wa_final-elos = wa_cardio_thoracic-ztreatextmlen.
        wa_final-curr_date = sys_date.
        wa_final-curr_time = systime_local.

        IF wa_cardio_thoracic-zcardpalhrtnorm EQ 'NORMAL'.
          wa_poh-poh_nrm = 'Yes'.
          wa_poh-poh_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zcardpalhrtnorm EQ 'ABNORMAL'.
          wa_poh-poh_nrm = 'No'.
          wa_poh-poh_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zcadraushrtnorm EQ 'NORMAL'.
          wa_aoh-aoh_nrm = 'Yes'.
          wa_aoh-aoh_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zcadraushrtnorm EQ 'ABNORMAL'.
          wa_aoh-aoh_nrm = 'No'.
          wa_aoh-aoh_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zcardmeabpnorm EQ 'NORMAL'.
          wa_mobp-mobp_nrm = 'Yes'.
          wa_mobp-mobp_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zcardmeabpnorm EQ 'ABNORMAL'.
          wa_mobp-mobp_nrm = 'No'.
          wa_mobp-mobp_abnrm = 'Yes'.
        ENDIF.


        IF wa_cardio_thoracic-zexamcaroartnorm EQ 'NORMAL'.
          wa_ca-ca_nrm = 'Yes'.
          wa_ca-ca_abnrm = 'No'.

        ELSEIF wa_cardio_thoracic-zexamcaroartnorm EQ 'ABNORMAL'.
          wa_ca-ca_nrm = 'No'.
          wa_ca-ca_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zexamabdoaornorm = 'NORMAL'.
          wa_aba-aa_nrm = 'Yes'.
          wa_aba-aa_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zexamabdoaornorm = 'ABNORMAL'.
          wa_aba-aa_nrm = 'No'.
          wa_aba-aa_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zexamfemoartnorm EQ 'NORMAL'.
          wa_fa-fa_nrm = 'Yes'.
          wa_fa-fa_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zexamfemoartnorm EQ 'ABNORMAL'.
          wa_fa-fa_nrm = 'No'.
          wa_fa-fa_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zexampeadpulnorm EQ 'NORMAL'.
          wa_pp-pp_nrm = 'Yes'.
          wa_pp-pp_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zexampeadpulnorm EQ 'ABNORMAL'.
          wa_pp-pp_nrm = 'No'.
          wa_pp-pp_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zexamextperinorm EQ 'NORMAL'.
          wa_eop-eopeav_nrm = 'Yes'.
          wa_eop-eopeav_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zexamextperinorm EQ 'ABNORMAL'.
          wa_eop-eopeav_nrm = 'No'.
          wa_eop-eopeav_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zresparenorm = 'NORMAL'.
          wa_aore-aore_nrm = 'Yes'.
          wa_aore-aore_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zresparenorm = 'ABNORMAL'.
          wa_aore-aore_nrm = 'No'.
          wa_aore-aore_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zrespaolnorm EQ 'NORMAL'.
          wa_aol-aol_nrm = 'Yes'.
          wa_aol-aol_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zrespaolnorm EQ 'ABNORMAL'.
          wa_aol-aol_nrm = 'No'.
          wa_aol-aol_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zgasaswom EQ 'NORMAL'.
          wa_abswom-abswom_nrm = 'Yes'.
          wa_abswom-abswom_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zgasaswom EQ 'ABNORMAL'.
          wa_abswom-abswom_nrm = 'No'.
          wa_abswom-abswom_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zgasnhep EQ 'NORMAL'.
          wa_nh-nh_nrm = 'Yes'.
          wa_nh-nh_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zgasnhep = 'ABNORMAL'.
          wa_nh-nh_nrm = 'No'.
          wa_nh-nh_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zgasgn EQ 'NORMAL'.
          wa_gn-gn_nrm = 'Yes'.
          wa_gn-gn_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zgasgn EQ 'ABNORMAL'.
          wa_gn-gn_nrm = 'No'.
          wa_gn-gn_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zneubamsi EQ 'NORMAL'.
          wa_bamsi-bamsi_nrm = 'Yes'.
          wa_bamsi-bamsi_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zneubamsi EQ 'ABNORMAL'.
          wa_bamsi-bamsi_nrm = 'No'.
          wa_bamsi-bamsi_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zneumn EQ 'NORMAL'.
          wa_mae-mae_nrm = 'Yes'.
          wa_mae-mae_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zneumn EQ 'ABNORMAL'.
          wa_mae-mae_nrm = 'No'.
          wa_mae-mae_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardio_thoracic-zneuotpp EQ 'NORMAL'.
          wa_otpp-otpp_nrm = 'Yes'.
          wa_otpp-otpp_abnrm = 'No'.
        ELSEIF wa_cardio_thoracic-zneuotpp EQ 'ABNORMAL'.
          wa_otpp-otpp_nrm = 'No'.
          wa_otpp-otpp_abnrm = 'Yes'.
        ENDIF.

        SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_cardio_thoracic-zcreatedby INTO @DATA(user_details).
*        SELECT SINGLE * FROM zclinic_book WHERE opd_id = @wa_ophthal-opdbill INTO @DATA(cliic_booking).
        SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user_details-doctorid
        INTO @DATA(doc_details).
        wa_final-degree  = doc_details-doctordegree.
        wa_final-registration  = doc_details-doctorreg.
        wa_final-doctor_name  = doc_details-doctorname.
**********************************************************************
        SORT it_med_pdf BY slno ASCENDING.
        DATA(note_flag) = 1.
        LOOP AT it_med_pdf INTO DATA(wa_med_pdf).
          IF wa_med_pdf-productstatus IS NOT INITIAL.
            CONCATENATE wa_med_pdf-medcinname '(' wa_med_pdf-productstatus ')' INTO wa_medicine-medicine_name SEPARATED BY space.
          ELSE.
            wa_medicine-medicine_name = wa_med_pdf-medcinname.
          ENDIF.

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

        APPEND wa_poh TO it_poh.
        CLEAR: wa_poh.

        APPEND wa_aoh TO it_aoh.
        CLEAR: wa_aoh.

        APPEND wa_mobp TO it_mobp.
        CLEAR: wa_mobp.

        APPEND wa_ca TO it_ca.
        CLEAR: wa_ca.

        APPEND wa_aba TO it_aba.
        CLEAR: wa_aba.

        APPEND wa_fa TO it_fa.
        CLEAR: wa_fa.

        APPEND wa_pp TO it_pp.
        CLEAR: wa_pp.


        APPEND wa_eop TO it_eop.
        CLEAR: wa_eop.

        APPEND wa_aore TO it_aore.
        CLEAR: wa_aore.

        APPEND wa_aol TO it_aol.
        CLEAR: wa_aol.

        APPEND wa_cardio_abnrm TO it_cardio_abnrm.
        CLEAR: wa_cardio_abnrm.

        APPEND wa_resp_abnrm TO it_resp_abnrm.
        CLEAR: wa_resp_abnrm.

        APPEND wa_gastro_abnrm TO it_gastro_abnrm.
        CLEAR: wa_gastro_abnrm.

        APPEND wa_neuro_abnrm TO it_neuro_abnrm.
        CLEAR: wa_neuro_abnrm.

*******************************************************************************************
** START: Missing code added, to print values in the PDF | Pritam Chattopadhyay 14-04-2026
*******************************************************************************************

        APPEND wa_abswom TO it_abswom.
        CLEAR: wa_abswom.

        APPEND wa_nh TO it_nh.
        CLEAR: wa_nh.

        APPEND wa_gn TO it_gn.
        CLEAR: wa_gn.

        APPEND wa_bamsi TO it_bamsi.
        CLEAR: wa_bamsi.

        APPEND wa_mae TO it_mae.
        CLEAR: wa_mae.

        APPEND wa_otpp TO it_otpp.
        CLEAR: wa_otpp.

******************************************************************************************
** END: Missing code added, to print values in the PDF | Pritam Chattopadhyay 14-04-2026
******************************************************************************************

        MOVE-CORRESPONDING it_poh TO wa_final-poh.
        MOVE-CORRESPONDING it_aoh TO wa_final-aoh.
        MOVE-CORRESPONDING it_mobp TO wa_final-mobp.
        MOVE-CORRESPONDING it_ca TO wa_final-ca.
        MOVE-CORRESPONDING it_aba TO wa_final-aba.
        MOVE-CORRESPONDING it_fa TO wa_final-fa.
        MOVE-CORRESPONDING it_pp TO wa_final-pp.
        MOVE-CORRESPONDING it_eop TO wa_final-eop.
        MOVE-CORRESPONDING it_aore TO wa_final-aore.
        MOVE-CORRESPONDING it_aol TO wa_final-aol.
        MOVE-CORRESPONDING it_abswom TO wa_final-abswom.
        MOVE-CORRESPONDING it_nh TO wa_final-nh.
        MOVE-CORRESPONDING it_gn TO wa_final-gn.
        MOVE-CORRESPONDING it_bamsi TO wa_final-bamsi.
        MOVE-CORRESPONDING it_otpp TO wa_final-otpp.
        MOVE-CORRESPONDING it_mae TO wa_final-mae.
        MOVE-CORRESPONDING it_cardio_abnrm TO wa_final-cardio_abnrm.
        MOVE-CORRESPONDING it_resp_abnrm TO wa_final-resp_abnrm.
        MOVE-CORRESPONDING it_gastro_abnrm TO wa_final-gastro_abnrm.
        MOVE-CORRESPONDING it_neuro_abnrm TO wa_final-neuro_abnrm.
        MOVE-CORRESPONDING it_medicine TO wa_final-medicine.
        MOVE-CORRESPONDING it_note TO wa_final-note.

        DATA(lo_xml_conv) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        CALL TRANSFORMATION zopd_cardio_thoracic_trans SOURCE root = wa_final  RESULT XML lo_xml_conv.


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

        DATA lv_form_name TYPE string.
        TRY.
            DATA(lv_system_url) = cl_abap_context_info=>get_system_url( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.

        " Route based on your specific tenant IDs for DEV and QAS
        IF lv_system_url CS 'my414791' OR lv_system_url CS 'my414896'.        "DEV & QAS
          lv_form_name = 'CARDIO_THORACIC_DEV'.
        ELSEIF lv_system_url CS 'my414054'.                                   "PRD
          lv_form_name = COND #( WHEN wa_patient-zloc_detl = 'KOLKATA'           " Added by Ishani Jana
                                  THEN 'CARDIO_THORACIC'
                                 WHEN wa_patient-zloc_detl = 'SILIGURI'
                                  THEN 'ZSL_CARDIO_THORACIC' ).
        ELSE.
          " Fallback in case of unexpected tenant execution
          lv_form_name = 'CARDIO_THORACIC'.
        ENDIF.

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

        TRY.
            "create http destination by url; API endpoint for API sandbox
*            DATA(lo_http_destination2_rcpt) =
*              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/CARDIO_THORACIC' ).

            DATA(lo_http_destination2_rcpt) =
                          cl_http_destination_provider=>create_by_url( i_url = lv_endpoint ).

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

        " Route based on your specific tenant IDs for DEV and QAS
        IF lv_system_url CS 'my414791' OR lv_system_url CS 'my414896'.    "DEV & QAS
          lv_form_name = 'CARDIO_THORACIC_DEV'.
        ELSEIF lv_system_url CS 'my414054'.                               "PRD
          lv_form_name = COND #( WHEN wa_patient-zloc_detl = 'KOLKATA'                 " Added by Ishani Jana
                                  THEN 'CARDIO_THORACIC'
                                 WHEN wa_patient-zloc_detl = 'SILIGURI'
                                  THEN 'ZSL_CARDIO_THORACIC' ).
        ELSE.
          " Fallback in case of unexpected tenant execution
          lv_form_name = 'CARDIO_THORACIC'.
        ENDIF.

        " Dynamically construct the endpoint string using string templates
        lv_endpoint = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.

        TRY.
            "create http destination by url; API endpoint for API sandbox
*            DATA(lo_http_destination3_rcpt) =
*              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/CARDIO_THORACIC/templates/CARDIO_THORACIC' ).

            DATA(lo_http_destination3_rcpt) =
                          cl_http_destination_provider=>create_by_url( i_url = lv_endpoint ).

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

        wa_cardio_thoracic-ctattachment = lv_pdf.
        wa_cardio_thoracic-ctzmimetype = 'APPLICATION/PDF'.

        CONCATENATE wa_cardio_thoracic-opdbill '.PDF' INTO wa_cardio_thoracic-ctfilename.

        MODIFY lt_cardio_thoracic_pdf FROM wa_cardio_thoracic TRANSPORTING ctattachment ctzmimetype ctfilename WHERE zuuid EQ wa_cardio_thoracic-zuuid.

        MODIFY ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
        ENTITY zopd_i_cardio_thoracic
        UPDATE FIELDS ( ctattachment ctzmimetype ctfilename )
        WITH CORRESPONDING #( lt_cardio_thoracic_pdf )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).

        READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
        ENTITY zopd_i_cardio_thoracic
        ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(final).

        result = VALUE #( FOR finals IN final
                 ( %tky   = finals-%tky
                   %param = finals ) ).
      ELSE.
        DATA reported_patient LIKE LINE OF reported-zopd_i_cardio_thoracic.

        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Please Save The Data First| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

        APPEND reported_patient  TO reported-zopd_i_cardio_thoracic.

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

  METHOD setpredefined_data.

    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
       ENTITY zopd_i_cardio_thoracic ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_cardio_thoracic).
    LOOP AT it_cardio_thoracic INTO DATA(wa_cardio_thoracic).


      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_cardio_thoracic-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.
      MODIFY ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
      ENTITY zopd_i_cardio_thoracic
      UPDATE FIELDS ( zphysbp zphysubp zphyprr zphyres zphytemp zphyht zphywt  zpainscore zpainscrn )
      WITH VALUE #( ( %key = wa_cardio_thoracic-%key
                      %is_draft = wa_cardio_thoracic-%is_draft

                      zphysubp          =  ls_nur_detl-bodypres
                      zphytemp         =  ls_nur_detl-bodytemp
                      zphyres         =  ls_nur_detl-resprate
                      zphyht       =  ls_nur_detl-height
                      zphywt       =  ls_nur_detl-weight
                      zphyprr       = ls_nur_detl-pulse
                      zpainscore    = ls_nur_detl-painscore
                      zpainscrn    = pain_screen

*                      phy_pulse        =  ls_nur_detl-pulse
*                      phy_rhythm       =  ls_nur_detl-resprate
                  %control  = VALUE #(

                      zphysubp           = if_abap_behv=>mk-on
                      zphytemp         = if_abap_behv=>mk-on
                      zphyres         = if_abap_behv=>mk-on
                      zphyht       = if_abap_behv=>mk-on
                      zphywt       = if_abap_behv=>mk-on
                      zphyprr       = if_abap_behv=>mk-on
                      zpainscore       = if_abap_behv=>mk-on
                      zpainscrn      = if_abap_behv=>mk-on

*                      phypulse        = if_abap_behv=>m7

                       ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_cba_child.

    SELECT opd_bill, slno FROM zcard_th_dt
      FOR ALL ENTRIES IN @entities
      WHERE opd_bill = @entities-opdbill
       INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_m TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zopd_card_th_med
       WHERE opd_bill = @ls_final_key-opdbill
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opd_bill = @ls_final_key-opdbill
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.

        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.


        IF lt_tab IS NOT INITIAL .   "Data"
          ls_item-slno = lv_itemno.

        ELSE.
          lv_m = lv_m + 1.
          ls_item-slno = lv_m.
        ENDIF.                             "Data"

        ls_item-opd_bill = ls_final_key-opdbill.


        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zopd_i_card_thora_medicine.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_authorizations.

  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'THORACIC'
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

*        IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
*      IF ls_auth-readflag = abap_true.
*        result-%action-Edit =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%action-Edit =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.


    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

    IF requested_authorizations-%action-cardio_thoracic = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-cardio_thoracic =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-cardio_thoracic =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."
  ENDMETHOD.

  METHOD fetchpreviousdata.

*--------------- Manjeet on -- Nov/25 -------------------------------*



    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
    ENTITY zopd_i_cardio_thoracic
    ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-fetchm = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zopd_card_thaor
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
        ENTITY zopd_i_cardio_thoracic BY \_child
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zopd_card_th_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
           ENTITY zopd_i_cardio_thoracic
           UPDATE FIELDS ( zchiefcomp zhistprstill zallergy zpainscrn zpainscore zpainmngt zpastmedhist zfamilyhist zsocialhist
                           zcurrmedi zgapdeve zgapnutri zgapothers zcardpalhrtnorm zcadraushrtnorm zcardmeabpnorm zexamcaroartnorm
                           zexamabdoaornorm zexamfemoartnorm zexampeadpulnorm zexamextperinorm zcardabnrmfnd zresparenorm
                           zrespaolnorm zrespabnrmfnd zgasaswom zgasnhep zgasgn zgasabnrmfnd zneumn zneuotpp zneuabnrmfnd
                           zprodia ztreatinvpln ztreathosp ztreatextmlen remarks ifother followdate )

           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

                           zchiefcomp       = ls_card-zchief_comp
                           zhistprstill     = ls_card-zhist_prst_ill
                           zallergy         = ls_card-zallergy
                           zpainscrn        = ls_card-zpain_scrn
                           zpainscore       = ls_card-zpain_score
                           zpainmngt        = ls_card-zpain_mngt
                           zpastmedhist     = ls_card-zpast_med_hist
                           zfamilyhist      = ls_card-zfamily_hist
                           zsocialhist      = ls_card-zsocial_hist
                           zcurrmedi        = ls_card-zcurr_medi
                           zgapdeve         = ls_card-zgap_deve
                           zgapnutri        = ls_card-zgap_nutri
                           zgapothers       = ls_card-zgap_others
                           zcardpalhrtnorm  = ls_card-zcard_pal_hrt_norm
                           zcadraushrtnorm  = ls_card-zcadr_aus_hrt_norm
                           zcardmeabpnorm   = ls_card-zcard_mea_bp_norm
                           zexamcaroartnorm = ls_card-zexam_caro_art_norm
                           zexamabdoaornorm = ls_card-zexam_abdo_aor_norm
                           zexamfemoartnorm = ls_card-zexam_femo_art_norm
                           zexampeadpulnorm = ls_card-zexam_pead_pul_norm
                           zexamextperinorm = ls_card-zexam_ext_peri_norm
                           zcardabnrmfnd    = ls_card-zcard_abnrm_fnd
                           zresparenorm     = ls_card-zresp_are_norm
                           zrespaolnorm     = ls_card-zresp_aol_norm
                           zrespabnrmfnd    = ls_card-zresp_abnrm_fnd
                           zgasaswom        = ls_card-zgas_aswom
                           zgasnhep         = ls_card-zgas_nhep
                           zgasgn           = ls_card-zgas_gn
                           zgasabnrmfnd     = ls_card-zgas_abnrm_fnd
                           zneumn           = ls_card-zneu_mn
                           zneuotpp         = ls_card-zneu_otpp
                           zneuabnrmfnd     = ls_card-zneu_abnrm_fnd
                           zprodia          = ls_card-zpro_dia
                           ztreatinvpln     = ls_card-ztreat_inv_pln
                           ztreathosp       = ls_card-ztreat_hosp
                           ztreatextmlen    = ls_card-ztreat_extm_len
                           remarks          = ls_card-remarks
                           ifother          = ls_card-ifother
                           followdate       = ls_card-followdate


                       %control  = VALUE #(

                           zchiefcomp       = if_abap_behv=>mk-on
                           zhistprstill     = if_abap_behv=>mk-on
                           zallergy         = if_abap_behv=>mk-on
                           zpainscrn        = if_abap_behv=>mk-on
                           zpainscore       = if_abap_behv=>mk-on
                           zpainmngt        = if_abap_behv=>mk-on
                           zpastmedhist     = if_abap_behv=>mk-on
                           zfamilyhist      = if_abap_behv=>mk-on
                           zsocialhist      = if_abap_behv=>mk-on
                           zcurrmedi        = if_abap_behv=>mk-on
                           zgapdeve         = if_abap_behv=>mk-on
                           zgapnutri        = if_abap_behv=>mk-on
                           zgapothers       = if_abap_behv=>mk-on
                           zcardpalhrtnorm  = if_abap_behv=>mk-on
                           zcadraushrtnorm  = if_abap_behv=>mk-on
                           zcardmeabpnorm   = if_abap_behv=>mk-on
                           zexamcaroartnorm = if_abap_behv=>mk-on
                           zexamabdoaornorm = if_abap_behv=>mk-on
                           zexamfemoartnorm = if_abap_behv=>mk-on
                           zexampeadpulnorm = if_abap_behv=>mk-on
                           zexamextperinorm = if_abap_behv=>mk-on
                           zcardabnrmfnd    = if_abap_behv=>mk-on
                           zresparenorm     = if_abap_behv=>mk-on
                           zrespaolnorm     = if_abap_behv=>mk-on
                           zrespabnrmfnd    = if_abap_behv=>mk-on
                           zgasaswom        = if_abap_behv=>mk-on
                           zgasnhep         = if_abap_behv=>mk-on
                           zgasgn           = if_abap_behv=>mk-on
                           zgasabnrmfnd     = if_abap_behv=>mk-on
                           zneumn           = if_abap_behv=>mk-on
                           zneuotpp         = if_abap_behv=>mk-on
                           zneuabnrmfnd     = if_abap_behv=>mk-on
                           zprodia          = if_abap_behv=>mk-on
                           ztreatinvpln     = if_abap_behv=>mk-on
                           ztreathosp       = if_abap_behv=>mk-on
                           ztreatextmlen    = if_abap_behv=>mk-on
                           remarks          = if_abap_behv=>mk-on
                           ifother          = if_abap_behv=>mk-on
                           followdate       = if_abap_behv=>mk-on

                            ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opd_bill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuuid      = wa_data-zuuid.
          ls_child-opd_bill   = wa_data-opdbill.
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

        MODIFY ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
          ENTITY zopd_i_cardio_thoracic
            CREATE BY \_child
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_child
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_data-%key          " parent key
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



  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zopd_i_cardio_thoracic.
    DATA reported_patient LIKE LINE OF reported-zopd_i_cardio_thoracic.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zopd_i_cardio_thoracic IN LOCAL MODE
    ENTITY zopd_i_cardio_thoracic
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zopd_i_cardio_thoracic
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zopd_i_cardio_thoracic.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zopd_i_cardio_thoracic.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
