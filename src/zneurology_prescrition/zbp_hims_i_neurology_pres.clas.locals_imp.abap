CLASS lhc_zhims_i_zopd_neur_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zopd_neur_med~mandatory_field_check.

ENDCLASS.

CLASS lhc_zhims_i_zopd_neur_med IMPLEMENTATION.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zopd_neur_med.
    DATA reported_patient LIKE LINE OF reported-zhims_i_zopd_neur_med.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
    ENTITY zhims_i_zopd_neur_med
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zopd_neur_med
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zopd_neur_med.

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

          APPEND reported_patient  TO reported-zhims_i_zopd_neur_med.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_neurology_pres DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_neurology_pres RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_neurology_pres RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_neurology_pres~print.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_neurology_pres~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_neurology_pres~system_datetime.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_neurology_pres RESULT result.
    METHODS fetchdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_neurology_pres~fetchdata.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_neurology_pres~mandatory_field_check.

    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:
      __close_request,
      __conv_path
        IMPORTING
                  iv_path        TYPE string
        RETURNING VALUE(rv_path) TYPE string,
      __get_request
        RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request,
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data,
      __execute
        IMPORTING
                  i_method           TYPE if_web_http_client=>method
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response,
      map_messages
        IMPORTING
          opd_bill TYPE zadm_id
          messages TYPE any
        CHANGING
          failed   TYPE any
          reported TYPE any.

    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_neurology_pres\_med.


ENDCLASS.

CLASS lhc_zhims_i_neurology_pres IMPLEMENTATION.
  METHOD __close_request.

  ENDMETHOD.
  METHOD map_messages.

  ENDMETHOD.
  METHOD __conv_path.

  ENDMETHOD.

  METHOD __get_request.
    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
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

  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        DATA(response_body) = ro_response->get_text( ).
        DATA(response_headers) = ro_response->get_header_fields( ).
      CATCH cx_web_message_error.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).

    ENDTRY.
  ENDMETHOD.
  METHOD get_instance_authorizations.

  ENDMETHOD.


  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NEURO'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
    IF requested_authorizations-%action-print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
   ENTITY zhims_i_neurology_pres
   ALL  FIELDS
   WITH CORRESPONDING #( keys )
   RESULT DATA(lt_nuerology).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NEURO'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*  SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'PSYCH_MED'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth_med).
    LOOP AT lt_nuerology ASSIGNING FIELD-SYMBOL(<fs_neurology>).
      SELECT SINGLE * FROM zpresc_paedia
          WHERE zuid = @<fs_neurology>-zuid
          AND opd_bill = @<fs_neurology>-opdbill
          INTO @DATA(neuro_db) .
      APPEND VALUE #( %tky = <fs_neurology>-%tky

      %field-respeffab    = COND #(  WHEN <fs_neurology>-respeff         = 'NO'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
      %field-respausab    = COND #(  WHEN <fs_neurology>-respaus         = 'NO'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
      %field-respperab    = COND #(  WHEN <fs_neurology>-respper         = 'NO'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
      %field-cardpulseab  = COND #(  WHEN <fs_neurology>-cardpulse       = 'NO'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
      %field-cardrrrab    = COND #(  WHEN <fs_neurology>-cardrrr         = 'NO'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
      %field-card_peri_ab = COND #(  WHEN <fs_neurology>-card_peri       = 'NO'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
      %field-eyeopthab    = COND #(  WHEN <fs_neurology>-eyeopth         = 'NO'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
      %field-elos         = COND #(  WHEN <fs_neurology>-hospitalization = 'YES'
                                     THEN if_abap_behv=>fc-f-mandatory
                                     ELSE if_abap_behv=>fc-f-read_only )
*      %field-painscore    = COND #(  WHEN <fs_neurology>-painscreening   = 'YES'
*                                     THEN if_abap_behv=>fc-f-mandatory
*                                     ELSE if_abap_behv=>fc-f-read_only )
*      %field-painmanage   = COND #(  WHEN <fs_neurology>-painscreening   = 'YES'
*                                     THEN if_abap_behv=>fc-f-mandatory
*                                     ELSE if_abap_behv=>fc-f-read_only )
      %update = COND #( WHEN ls_auth-updateflag = abap_true OR neuro_db IS INITIAL
                                     THEN if_abap_behv=>fc-o-enabled
                                     ELSE if_abap_behv=>fc-o-disabled )
      %action-edit = COND #( WHEN ls_auth-updateflag = abap_true OR neuro_db IS INITIAL
                                     THEN if_abap_behv=>fc-o-enabled
                                     ELSE if_abap_behv=>fc-o-disabled )
      %delete = COND #( WHEN ls_auth-deleteflag = abap_true
                                     THEN if_abap_behv=>fc-o-enabled
                                     ELSE if_abap_behv=>fc-o-disabled )
      %action-print = COND #( WHEN ls_auth-readflag = abap_true
                                   AND <fs_neurology>-%is_draft = if_abap_behv=>mk-off
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
       ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD print.
    TYPES: BEGIN OF ty_row2,
             res1y  TYPE string,
             res1n  TYPE string,
             res1ab TYPE string,
           END OF ty_row2.

    TYPES: BEGIN OF ty_row3,
             res2y  TYPE string,
             res2n  TYPE string,
             res2ab TYPE string,
           END OF ty_row3.

    TYPES: BEGIN OF ty_row4,
             res3y  TYPE string,
             res3n  TYPE string,
             res3ab TYPE string,
           END OF ty_row4.
    TYPES: BEGIN OF ty_row6,
             car1y  TYPE string,
             car1n  TYPE string,
             car1ab TYPE string,
           END OF ty_row6.

    TYPES: BEGIN OF ty_row7,
             car2y  TYPE string,
             car2n  TYPE string,
             car2ab TYPE string,
           END OF ty_row7.

    TYPES: BEGIN OF ty_row8,

             car3y  TYPE string,
             car3n  TYPE string,
             car3ab TYPE string,
           END OF ty_row8.

    TYPES: BEGIN OF ty_erow2,
             eye1y  TYPE string,
             eye1n  TYPE string,
             eye1ab TYPE string,
           END OF ty_erow2.

    TYPES: BEGIN OF ty_drow1,
             bicep_r TYPE string,
             bicep_l TYPE string,
           END OF ty_drow1.

    TYPES: BEGIN OF ty_drow2,
             supina_r TYPE string,
             supina_l TYPE string,
           END OF ty_drow2.

    TYPES: BEGIN OF ty_drow3,
             tricep_r TYPE string,
             tricep_l TYPE string,
           END OF ty_drow3.

    TYPES: BEGIN OF ty_drow4,
             knee_r TYPE string,
             knee_l TYPE string,
           END OF ty_drow4.

    TYPES: BEGIN OF ty_drow5,
             ankle_r TYPE string,
             ankle_l TYPE string,
           END OF ty_drow5.

    TYPES: BEGIN OF ty_drow6,
             cloun_r TYPE string,
             cloun_l TYPE string,
           END OF ty_drow6.
    TYPES: BEGIN OF ty_srow1,
             plant_r TYPE string,
             plant_l TYPE string,
           END OF ty_srow1.

    TYPES: BEGIN OF ty_srow2,
             abdom_r TYPE string,
             abdom_l TYPE string,
           END OF ty_srow2.
    TYPES: BEGIN OF ty_mrow2,
             mus1y TYPE string,
             mus1n TYPE string,
           END OF ty_mrow2.

    TYPES: BEGIN OF ty_mrow3,
             mus2y TYPE string,
             mus2n TYPE string,
           END OF ty_mrow3.

    TYPES: BEGIN OF ty_mrow4,
             mus3y TYPE string,
             mus3n TYPE string,
           END OF ty_mrow4.
    DATA: it_row2  TYPE STANDARD TABLE OF ty_row2  WITH EMPTY KEY,
          wa_row2  TYPE ty_row2,

          it_row3  TYPE STANDARD TABLE OF ty_row3  WITH EMPTY KEY,
          wa_row3  TYPE ty_row3,

          it_row4  TYPE STANDARD TABLE OF ty_row4  WITH EMPTY KEY,
          wa_row4  TYPE ty_row4,

          it_row6  TYPE STANDARD TABLE OF ty_row6  WITH EMPTY KEY,
          wa_row6  TYPE ty_row6,

          it_row7  TYPE STANDARD TABLE OF ty_row7  WITH EMPTY KEY,
          wa_row7  TYPE ty_row7,

          it_row8  TYPE STANDARD TABLE OF ty_row8  WITH EMPTY KEY,
          wa_row8  TYPE ty_row8,

          it_drow1 TYPE STANDARD TABLE OF ty_drow1  WITH EMPTY KEY,
          wa_drow1 TYPE ty_drow1,

          it_drow2 TYPE STANDARD TABLE OF ty_drow2  WITH EMPTY KEY,
          wa_drow2 TYPE ty_drow2,

          it_drow3 TYPE STANDARD TABLE OF ty_drow3  WITH EMPTY KEY,
          wa_drow3 TYPE ty_drow3,

          it_drow4 TYPE STANDARD TABLE OF ty_drow4  WITH EMPTY KEY,
          wa_drow4 TYPE ty_drow4,

          it_drow5 TYPE STANDARD TABLE OF ty_drow5  WITH EMPTY KEY,
          wa_drow5 TYPE ty_drow5,

          it_drow6 TYPE STANDARD TABLE OF ty_drow6  WITH EMPTY KEY,
          wa_drow6 TYPE ty_drow6,

          it_erow2 TYPE STANDARD TABLE OF ty_erow2  WITH EMPTY KEY,
          wa_erow2 TYPE ty_erow2,

          it_srow1 TYPE STANDARD TABLE OF ty_srow1  WITH EMPTY KEY,
          wa_srow1 TYPE ty_srow1,

          it_srow2 TYPE STANDARD TABLE OF ty_srow2  WITH EMPTY KEY,
          wa_srow2 TYPE ty_srow2,

          it_mrow2 TYPE STANDARD TABLE OF ty_mrow2  WITH EMPTY KEY,
          wa_mrow2 TYPE ty_mrow2,

          it_mrow3 TYPE STANDARD TABLE OF ty_mrow3  WITH EMPTY KEY,
          wa_mrow3 TYPE ty_mrow3,

          it_mrow4 TYPE STANDARD TABLE OF ty_mrow4  WITH EMPTY KEY,
          wa_mrow4 TYPE ty_mrow4.
    TYPES : BEGIN OF ty_med_head,
              med_head_name TYPE c LENGTH 50,
              med_head_rout TYPE c LENGTH 50,
              med_head_fre  TYPE c LENGTH 50,
              med_head_valu TYPE c LENGTH 50,
              med_head_dur  TYPE c LENGTH 50,
              med_head_when TYPE c LENGTH 50,
            END OF ty_med_head.
    TYPES : BEGIN OF ty_med_item,
              med_name  TYPE string,
              med_route TYPE c LENGTH 50,
              med_fre   TYPE c LENGTH 50,
              med_valu  TYPE c LENGTH 50,
              med_dur   TYPE c LENGTH 50,
              med_when  TYPE c LENGTH 50,
            END OF ty_med_item.
    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.
    DATA: wa_meditem TYPE ty_med_item,
          it_meditem TYPE TABLE OF ty_med_item.
    DATA: wa_medhead TYPE ty_med_head,
          it_medhead TYPE TABLE OF ty_med_head.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.

    TYPES: BEGIN OF ty_root,
             opd_bill          TYPE string,
             patname           TYPE string,
             doc_name          TYPE string,
             bill_date         TYPE string,
             pat_age           TYPE string,
             uhid              TYPE string,
             gender            TYPE string,
             vist_date         TYPE string,
             payername         TYPE string,
             nopain            TYPE string,
             pain              TYPE string,
             pain_score        TYPE string,
             pain_scoretxt     TYPE string,
             pain_m_n          TYPE string,
             pain_m_y          TYPE string,
             past_medi         TYPE string,
             family_hist       TYPE string,
             social_hist       TYPE string,
             current_medi      TYPE string,
             bp                TYPE string,
             temp              TYPE string,
             resp              TYPE string,
             height            TYPE string,
             weight            TYPE string,
             hr                TYPE string,
             rhythm            TYPE string,
             spo2              TYPE string,
             chiefvalue        TYPE string,
             present_val       TYPE string,
             allergy           TYPE string,
             nuyes             TYPE string,
             prognosis         TYPE string,
             develop           TYPE string,
             phynote           TYPE string,
             row2              TYPE STANDARD TABLE OF ty_row2   WITH EMPTY KEY,
             row3              TYPE STANDARD TABLE OF ty_row3   WITH EMPTY KEY,
             row4              TYPE STANDARD TABLE OF ty_row4   WITH EMPTY KEY,
             row6              TYPE STANDARD TABLE OF ty_row6   WITH EMPTY KEY,
             row7              TYPE STANDARD TABLE OF ty_row7   WITH EMPTY KEY,
             row8              TYPE STANDARD TABLE OF ty_row8   WITH EMPTY KEY,
             appear            TYPE string,
             oth_find          TYPE string,
             erow2             TYPE STANDARD TABLE OF ty_erow2   WITH EMPTY KEY,
             neex_mental       TYPE string,
             neex_gcs          TYPE string,
             neex_eo           TYPE string,
             neex_bvr          TYPE string,
             neex_bmr          TYPE string,
             neexhead          TYPE string,
             neex_speech       TYPE string,
             neex_carnialvalue TYPE string,
             neex_carnialtext  TYPE string,
             neex_motor        TYPE string,
             neex_invol        TYPE string,
             neex_sensory      TYPE string,
             handedr           TYPE string,
             handedl           TYPE string,
             drow1             TYPE STANDARD TABLE OF ty_drow1   WITH EMPTY KEY,
             drow2             TYPE STANDARD TABLE OF ty_drow2   WITH EMPTY KEY,
             drow3             TYPE STANDARD TABLE OF ty_drow3   WITH EMPTY KEY,
             drow4             TYPE STANDARD TABLE OF ty_drow4   WITH EMPTY KEY,
             drow5             TYPE STANDARD TABLE OF ty_drow5   WITH EMPTY KEY,
             drow6             TYPE STANDARD TABLE OF ty_drow6   WITH EMPTY KEY,
             srow1             TYPE STANDARD TABLE OF ty_srow1   WITH EMPTY KEY,
             srow2             TYPE STANDARD TABLE OF ty_srow2   WITH EMPTY KEY,
             neex_ref_path     TYPE string,
             neex_coor         TYPE string,
             neex_spin         TYPE string,
             neex_gait         TYPE string,
             neex_peri         TYPE string,
             neex_irri         TYPE string,
             mrow2             TYPE STANDARD TABLE OF ty_mrow2   WITH EMPTY KEY,
             mrow3             TYPE STANDARD TABLE OF ty_mrow3   WITH EMPTY KEY,
             mrow4             TYPE STANDARD TABLE OF ty_mrow4   WITH EMPTY KEY,
             diff_dio          TYPE string,
             inv_plan          TYPE string,
             main_treat        TYPE string,
             hr_yes            TYPE string,
             hr_no             TYPE string,
             elos              TYPE string,
             curr_date         TYPE string,
             curr_time         TYPE string,
             signature         TYPE zattach,
             med_head          TYPE STANDARD TABLE OF ty_med_head WITH NON-UNIQUE DEFAULT KEY,
             med_item          TYPE STANDARD TABLE OF ty_med_item WITH NON-UNIQUE DEFAULT KEY,
             note              TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             remarks           TYPE string,
             ifother           TYPE string,
             docname2          TYPE string,
             doc_degree        TYPE string,
             doc_reg           TYPE string,
             follow_date       TYPE string,
           END OF ty_root.

    DATA : it_xml TYPE STANDARD TABLE OF ty_root,
           wa_xml TYPE ty_root.
****************************************************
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

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.


    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.
    DATA: lv_cdate TYPE datum .

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
               ENTITY zhims_i_neurology_pres ALL FIELDS WITH
               CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
     ENTITY zhims_i_neurology_pres  BY \_med ALL FIELDS WITH
     CORRESPONDING #( keys )
     RESULT DATA(it_med_pdf).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @wa_nurse-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @wa_nurse-opdbill AND doctorid = @wa_nurse-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @wa_nurse-patientid
      INTO  @DATA(ls_patreg).
      DATA(obj_class) = NEW zdate_to_age(  ).
      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = ls_patreg-zdob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.
      SHIFT ls_patreg-zage LEFT DELETING LEADING '0'.
      IF ls_patreg-zdob IS NOT INITIAL.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE ls_patreg-zage ls_patreg-zage_unit INTO wa_xml-pat_age SEPARATED BY space.
      ENDIF.
      CONCATENATE ls_patreg-ztitle ls_patreg-zfname ls_patreg-zmname ls_patreg-zlname INTO wa_xml-patname SEPARATED BY space.
      wa_xml-payername         = ls_payer-payername.
      wa_xml-opd_bill          = wa_nurse-opdbill.
*      wa_xml-patname           = ls_payer-pat_name.
      wa_xml-doc_name          = ls_clinic-docname.
      wa_xml-bill_date         = ls_payer-zdate.
      wa_xml-uhid              = wa_nurse-patientid.
      wa_xml-gender            = ls_patreg-zgender.
      wa_xml-vist_date         = ls_clinic-book_date.


      IF wa_nurse-painscreening = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = wa_nurse-painscore.
        IF wa_nurse-painmanage = 'YES'.
          wa_xml-pain_m_n      = '0'.
          wa_xml-pain_m_y      = '1'.
        ELSEIF  wa_nurse-painmanage = 'NO'.
          wa_xml-pain_m_n      = '1'.
          wa_xml-pain_m_y      = '0'.
        ENDIF.
      ELSEIF wa_nurse-painscreening = 'NO'.
        wa_xml-nopain        = '1'.
        wa_xml-pain          = '0'.
      ENDIF.
      wa_xml-chiefvalue    = wa_nurse-chiefcomp.
      wa_xml-present_val   = wa_nurse-histprestillness.
      wa_xml-allergy    = wa_nurse-allergy.
      wa_xml-past_medi     = wa_nurse-medhist.
      wa_xml-family_hist   = wa_nurse-famhist.
      wa_xml-social_hist   = wa_nurse-sochist.

      wa_xml-current_medi  = wa_nurse-currmed.

      wa_xml-hr            = wa_nurse-phyhr.
      wa_xml-bp            = wa_nurse-phybp.
      wa_xml-resp          = wa_nurse-phyresp.
      wa_xml-spo2          = wa_nurse-physpo2.
      wa_xml-height        = wa_nurse-phyheight.
      wa_xml-weight        = wa_nurse-phyweight.
      wa_xml-temp          = wa_nurse-phytemp.
      wa_xml-phynote       = wa_nurse-phy_note.
      wa_xml-prognosis     = wa_nurse-prognosis.
      wa_xml-develop       = wa_nurse-development.

      wa_xml-nuyes         = wa_nurse-nutrition.

      wa_xml-oth_find            = wa_nurse-otherfind    .
      wa_xml-appear              = wa_nurse-appearance   .
      wa_xml-neex_mental         = wa_nurse-neexmental     .
      wa_xml-neex_gcs            = wa_nurse-neexgcs   .
      wa_xml-neex_eo             = wa_nurse-neexeo      .
      wa_xml-neex_bvr            = wa_nurse-neexbvr       .
      wa_xml-neex_bmr            = wa_nurse-neexbmr      .
      wa_xml-neexhead            = wa_nurse-neexhead      .
      wa_xml-neex_speech         = wa_nurse-neexspeech     .
      wa_xml-neex_carnialvalue   = wa_nurse-neexcravalue   .
      wa_xml-neex_carnialtext    = wa_nurse-neexcratext  .
      wa_xml-neex_motor          = wa_nurse-neexmotor .
      wa_xml-neex_invol          = wa_nurse-neexinvmov    .
      wa_xml-neex_sensory        = wa_nurse-neex_sensor   .
      IF wa_nurse-neexhand = 'L'.
        wa_xml-handedr  = '0'.
        wa_xml-handedl = '1'.
      ELSEIF wa_nurse-neexhand  = 'R'.
        wa_xml-handedr  = '1'.
        wa_xml-handedl = '0'.
      ENDIF.
      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @wa_nurse-zcreatedby INTO @wa_xml-signature.
      wa_xml-neex_coor       = wa_nurse-neexcoord  .
      wa_xml-neex_spin       = wa_nurse-neexspine  .
      wa_xml-neex_gait       = wa_nurse-neexgait   .
      wa_xml-neex_peri       = wa_nurse-neexperans .
      wa_xml-neex_irri       = wa_nurse-neexmeniirr.
      wa_xml-neex_ref_path   = wa_nurse-neexrefpath.

      IF wa_nurse-respeff       = 'YES'.   wa_row2-res1y  = 'YES' .   ELSEIF wa_nurse-respeff       = 'NO'.   wa_row2-res1n  = 'NO'.   wa_row2-res1ab  = wa_nurse-respeffab    . ENDIF.
      IF wa_nurse-respaus       = 'YES'.   wa_row3-res2y  = 'YES' .   ELSEIF wa_nurse-respaus       = 'NO'.   wa_row3-res2n  = 'NO'.   wa_row3-res2ab  = wa_nurse-respausab    . ENDIF.
      IF wa_nurse-respper       = 'YES'.   wa_row4-res3y  = 'YES' .   ELSEIF wa_nurse-respper       = 'NO'.   wa_row4-res3n  = 'NO'.   wa_row4-res3ab  = wa_nurse-respperab    . ENDIF.
      IF wa_nurse-cardpulse     = 'YES'.   wa_row6-car1y = 'YES' .   ELSEIF wa_nurse-cardpulse     = 'NO'.  wa_row6-car1n  = 'NO'.  wa_row6-car1ab = wa_nurse-cardpulseab   . ENDIF.
      IF wa_nurse-cardrrr       = 'YES'.   wa_row7-car2y = 'YES' .   ELSEIF wa_nurse-cardrrr       = 'NO'.  wa_row7-car2n  = 'NO'.  wa_row7-car2ab = wa_nurse-cardrrrab     . ENDIF.
      IF wa_nurse-card_peri     = 'YES'.   wa_row8-car3y = 'YES'.    ELSEIF wa_nurse-card_peri     = 'NO'.  wa_row8-car3n  = 'NO'.  wa_row8-car3ab = wa_nurse-card_peri_ab  . ENDIF.
      IF wa_nurse-eyeopth       = 'YES'.   wa_erow2-eye1y = 'YES'.    ELSEIF wa_nurse-eyeopth       = 'NO'.  wa_erow2-eye1n  = 'NO'.  wa_erow2-eye1ab = wa_nurse-eyeopthab     . ENDIF.
      IF wa_nurse-musgait       = 'YES'.   wa_mrow2-mus1y = 'YES'.  ELSEIF wa_nurse-musgait       = 'NO'.   wa_mrow2-mus1n = 'NO'.    ENDIF .
      IF wa_nurse-musstrength   = 'YES'.   wa_mrow3-mus2y = 'YES'.  ELSEIF wa_nurse-musstrength   = 'NO'.   wa_mrow3-mus2n = 'NO'.    ENDIF .
      IF wa_nurse-mustone       = 'YES'.   wa_mrow4-mus3y = 'YES'.  ELSEIF wa_nurse-mustone       = 'NO'.   wa_mrow4-mus3n = 'NO'.    ENDIF .
      IF wa_nurse-neexrefdbicep  = 'L'.    wa_drow1-bicep_l = 'LEFT'.  ELSEIF wa_nurse-neexrefdbicep  =  'R'.   wa_drow1-bicep_r = 'RIGHT'.    ENDIF .
      IF wa_nurse-neexrefdsupina = 'L'.   wa_drow2-supina_l = 'LEFT'.  ELSEIF wa_nurse-neexrefdsupina =  'R'.  wa_drow2-supina_r = 'RIGHT'.    ENDIF .
      IF wa_nurse-neexrefdtricep = 'L'.   wa_drow3-tricep_l = 'LEFT'.  ELSEIF wa_nurse-neexrefdtricep =  'R'.  wa_drow3-tricep_r = 'RIGHT'.    ENDIF .
      IF wa_nurse-neexrefdknee   = 'L'.     wa_drow4-knee_l = 'LEFT'.  ELSEIF wa_nurse-neexrefdknee   =  'R'.    wa_drow4-knee_r = 'RIGHT'.    ENDIF .
      IF wa_nurse-neexrefdankle  = 'L'.    wa_drow5-ankle_l = 'LEFT'.  ELSEIF wa_nurse-neexrefdankle  =  'R'.   wa_drow5-ankle_r = 'RIGHT'.    ENDIF .
      IF wa_nurse-neexrefdclouns = 'L'.    wa_drow6-cloun_l = 'LEFT'.  ELSEIF wa_nurse-neexrefdclouns =  'R'.   wa_drow6-cloun_r = 'RIGHT'.    ENDIF .
      IF wa_nurse-neexrefsplant  = 'L'.    wa_srow1-plant_l = 'LEFT'.  ELSEIF wa_nurse-neexrefsplant  =  'R'.   wa_srow1-plant_r = 'RIGHT'.    ENDIF .
      IF wa_nurse-neexrefsabdom  = 'L'.    wa_srow2-abdom_l = 'LEFT'.  ELSEIF wa_nurse-neexrefsabdom  =  'R'.   wa_srow2-abdom_r = 'RIGHT'.    ENDIF .

      APPEND wa_row2  TO  it_row2  .
      APPEND wa_row3  TO  it_row3  .
      APPEND wa_row4  TO  it_row4  .
      APPEND wa_row6  TO  it_row6  .
      APPEND wa_row7  TO  it_row7  .
      APPEND wa_row8  TO  it_row8  .
      APPEND wa_erow2 TO  it_erow2 .
      APPEND wa_mrow2 TO  it_mrow2 .
      APPEND wa_mrow3 TO  it_mrow3 .
      APPEND wa_mrow4 TO  it_mrow4 .
      APPEND wa_drow1 TO  it_drow1 .
      APPEND wa_drow2 TO  it_drow2 .
      APPEND wa_drow3 TO  it_drow3 .
      APPEND wa_drow4 TO  it_drow4 .
      APPEND wa_drow5 TO  it_drow5 .
      APPEND wa_drow6 TO  it_drow6 .
      APPEND wa_srow1 TO  it_srow1 .
      APPEND wa_srow2 TO  it_srow2 .


      wa_xml-diff_dio = wa_nurse-diagnosis.

      wa_xml-inv_plan = wa_nurse-investigation.
      wa_xml-main_treat = wa_nurse-medadvice.

      IF wa_nurse-hospitalization = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = wa_nurse-elos.
      ELSEIF wa_nurse-hospitalization = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      wa_xml-curr_date = sys_date.
      wa_xml-curr_time = systime_local.

*** START of Change sapex

      wa_xml-remarks         = wa_nurse-remarks.
      wa_xml-ifother        = wa_nurse-others.
      DATA(followdate) = | { wa_nurse-fdate DATE = USER } |.
      wa_xml-follow_date     =  wa_nurse-fdate.
      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_nurse-zcreatedby INTO @DATA(user).
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user-doctorid
      INTO @DATA(doc_details).
      wa_xml-doc_degree  = doc_details-doctordegree.
      wa_xml-doc_reg  = doc_details-doctorreg.
      wa_xml-docname2 = ls_clinic-docname.

      SORT : it_med_pdf BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_med_pdf ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
        wa_medhead-med_head_name   = 'Medicine Name'.
        wa_medhead-med_head_rout   = 'Route'.
        wa_medhead-med_head_fre    = 'Dosage'.
        wa_medhead-med_head_valu   = 'Value'.
        wa_medhead-med_head_dur    = 'Duration'.
        wa_medhead-med_head_when   = 'When'.
        IF <fs_med_pdf>-productstatus IS NOT INITIAL.
          CONCATENATE <fs_med_pdf>-medcinname '(' <fs_med_pdf>-productstatus ')' INTO wa_meditem-med_name SEPARATED BY space.
        ELSE.
          wa_meditem-med_name = <fs_med_pdf>-medcinname.
        ENDIF.
        wa_meditem-med_when  =       <fs_med_pdf>-zwhen .
        wa_meditem-med_route =      <fs_med_pdf>-route.
        wa_meditem-med_valu  =       <fs_med_pdf>-value .
        wa_meditem-med_dur   =       <fs_med_pdf>-duration .
        wa_meditem-med_fre   =       <fs_med_pdf>-dosage .
        IF <fs_med_pdf>-note IS NOT INITIAL.
          IF note_flag = 1.
            wa_note-notetxt = 'NOTE :'.
            note_flag += 1.
          ENDIF.
          CONCATENATE <fs_med_pdf>-medcinname ':' <fs_med_pdf>-note INTO wa_note-notevalue SEPARATED BY space.
          APPEND wa_note TO it_note.
          CLEAR:  wa_note.
        ENDIF.

        APPEND wa_meditem TO it_meditem.
        CLEAR : wa_meditem .
      ENDLOOP.

      APPEND wa_medhead TO it_medhead.
      CLEAR: wa_medhead.
      MOVE-CORRESPONDING it_meditem TO wa_xml-med_item.
      MOVE-CORRESPONDING it_medhead TO wa_xml-med_head .
      MOVE-CORRESPONDING it_note TO wa_xml-note.
*** END of Change sapex
      MOVE-CORRESPONDING it_row2   TO wa_xml-row2   .
      MOVE-CORRESPONDING it_row3   TO wa_xml-row3   .
      MOVE-CORRESPONDING it_row4   TO wa_xml-row4   .
      MOVE-CORRESPONDING it_row6   TO wa_xml-row6   .
      MOVE-CORRESPONDING it_row7   TO wa_xml-row7   .
      MOVE-CORRESPONDING it_row8   TO wa_xml-row8   .

      MOVE-CORRESPONDING it_erow2  TO wa_xml-erow2  .
      MOVE-CORRESPONDING it_mrow2  TO wa_xml-mrow2  .
      MOVE-CORRESPONDING it_mrow3  TO wa_xml-mrow3  .
      MOVE-CORRESPONDING it_mrow4  TO wa_xml-mrow4  .

      MOVE-CORRESPONDING it_drow1  TO wa_xml-drow1  .
      MOVE-CORRESPONDING it_drow2  TO wa_xml-drow2  .
      MOVE-CORRESPONDING it_drow3  TO wa_xml-drow3  .
      MOVE-CORRESPONDING it_drow4  TO wa_xml-drow4  .
      MOVE-CORRESPONDING it_drow5  TO wa_xml-drow5  .
      MOVE-CORRESPONDING it_drow6  TO wa_xml-drow6  .
      MOVE-CORRESPONDING it_srow1  TO wa_xml-srow1  .
      MOVE-CORRESPONDING it_srow2  TO wa_xml-srow2  .



      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_opd_neurology SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
**********************************************************************
*                           Call Adobe Form
**********************************************************************

* Start Changes by Ishani Jana

      " Prepare form name based on location
      DATA(lv_form_name) = COND string( WHEN ls_patreg-zloc_detl = 'KOLKATA'
                                         THEN 'ZOPD_DOC_PRESC_NEUROLOGY'
                                        WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_NEUROLOGY' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana


      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
           cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC_NEUROLOGY' ).
          CLEAR lv_endpoint1.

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

          DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana

          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
           cl_http_destination_provider=>create_by_url( lv_endpoint2 ).                        " Added by Ishani Jana
*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC_NEUROLOGY/templates/ZOPD_DOC_PRESC_NEUROLOGY' ).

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

      wa_nurse-attachment = lv_pdf.
      wa_nurse-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' wa_nurse-opdbill  '.PDF' INTO wa_nurse-filename.


      MODIFY it_nursing FROM wa_nurse TRANSPORTING attachment mimetype filename WHERE zuid EQ wa_nurse-zuid.
      MODIFY ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
      ENTITY zhims_i_neurology_pres
      UPDATE FIELDS ( attachment mimetype filename  )
      WITH CORRESPONDING #( it_nursing )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).
    ENDLOOP.
  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
         ENTITY zhims_i_neurology_pres ALL FIELDS WITH
         CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.
      MODIFY ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
      ENTITY zhims_i_neurology_pres
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phytemp phyresp phyheight phyweight phy_note
                      painscore painscreening   )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname      = ls_pat_detl-patientname
                      gender           = ls_pat_detl-gender
                      patientid        = ls_pat_detl-patientid
                      opddate          = ls_pat_detl-opddate
                      doctorname       = ls_pat_detl-doctorname
                      doctorid         = ls_pat_detl-doctorid
                      age              = ls_pat_detl-age
                      ageunit          = ls_pat_detl-age_unit
                      payername        = ls_pat_detl-payername
                      phybp            = ls_nur_detl-bodypres
                      phytemp          = ls_nur_detl-bodytemp
                      phyresp          = ls_nur_detl-resprate
                      phyheight        = ls_nur_detl-height
                      phyweight        = ls_nur_detl-weight
                      painscore        = ls_nur_detl-painscore
                      painscreening    = pain_screen
                      phy_note         = ls_nur_detl-emrnote

                  %control  = VALUE #(
                      patientname      = if_abap_behv=>mk-on
                      gender           = if_abap_behv=>mk-on
                      patientid        = if_abap_behv=>mk-on
                      opddate          = if_abap_behv=>mk-on
                      doctorname       = if_abap_behv=>mk-on
                      doctorid         = if_abap_behv=>mk-on
                      age              = if_abap_behv=>mk-on
                      ageunit          = if_abap_behv=>mk-on
                      payername        = if_abap_behv=>mk-on
                      phybp            = if_abap_behv=>mk-on
                      phytemp          = if_abap_behv=>mk-on
                      phyresp          = if_abap_behv=>mk-on
                      phyheight        = if_abap_behv=>mk-on
                      phyweight        = if_abap_behv=>mk-on
                      painscore        = if_abap_behv=>mk-on
                      painscreening    = if_abap_behv=>mk-on
                      phy_note         = if_abap_behv=>mk-on

                       ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD system_datetime.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
      ENTITY zhims_i_neurology_pres ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
      ENTITY zhims_i_neurology_pres
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_nurs IN it_nursing (
                                                %key = ls_nurs-%key
                                                %is_draft = ls_nurs-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
  ENDMETHOD.

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuid FROM zneur_pres_meddt
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opdbill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
***********Modify by Ravi**********************
    DATA lv_m TYPE zopd_doc_ser-slno.
***********Modify by Ravi**********************
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zneur_pres_med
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
***********Modify by Ravi**************
        IF lt_tab IS NOT INITIAL.
          ls_item-slno = lv_itemno.
        ELSE.
          lv_m = lv_m + 1.
          ls_item-slno = lv_m.
        ENDIF.
***********Modify by Ravi*************
*        ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_neur_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

****************** Created by Ravi on 09/Nov/25 ***************************************
  METHOD fetchdata.

    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
      ENTITY zhims_i_neurology_pres
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-prevdata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zneurology_pres
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*

        READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
        ENTITY zhims_i_neurology_pres BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_med).


        SELECT * FROM zneur_pres_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
           ENTITY zhims_i_neurology_pres
           UPDATE FIELDS ( chiefcomp histprestillness painscreening painscore painmanage zdate ztime medhist
                           famhist sochist currmed "phyhr phybp phyresp physpo2 phyheight phyweight phytemp
                           nutrition appearance respeff respeffab respaus respausab respper respperab cardpulse
                           cardpulseab cardrrr cardrrrab card_peri card_peri_ab eyeopth eyeopthab otherfind
                           neexhand neexmental neexgcs neexeo neexbvr neexbmr neexhead neexspeech neexcratext
                           neexcravalue neexmotor neexinvmov neex_sensor neexrefdbicep neexrefdsupina
                           neexrefdtricep neexrefdknee neexrefdankle neexrefdclouns neexrefsplant neexrefsabdom
                           neexrefpath neexcoord neexspine neexgait neexperans neexmeniirr musgait musstrength
                           mustone diagnosis investigation medadvice hospitalization elos remarks allergy others
                           fdate )

           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft
                           chiefcomp        = ls_card-chief_comp
                           histprestillness = ls_card-hist_prest_illness
                           painscreening    = ls_card-painscreening
                           painscore        = ls_card-painscore
                           painmanage       = ls_card-painmanage
                           zdate            = ls_card-zdate
                           ztime            = ls_card-ztime
                           medhist          = ls_card-med_hist
                           famhist          = ls_card-fam_hist
                           sochist          = ls_card-soc_hist
                           currmed          = ls_card-curr_med
*                           phyhr            = ls_card-phy_hr
*                           phybp            = ls_card-phy_bp
*                           phyresp          = ls_card-phy_resp
*                           physpo2          = ls_card-phy_spo2
*                           phyheight        = ls_card-phy_height
*                           phyweight        = ls_card-phy_weight
*                           phytemp          = ls_card-phy_temp
                           nutrition        = ls_card-nutrition
                           appearance       = ls_card-appearance
                           respeff          = ls_card-resp_eff
                           respeffab        = ls_card-resp_eff_ab
                           respaus          = ls_card-resp_aus
                           respausab        = ls_card-resp_aus_ab
                           respper          = ls_card-resp_per
                           respperab        = ls_card-resp_per_ab
                           cardpulse        = ls_card-card_pulse
                           cardpulseab      = ls_card-card_pulse_ab
                           cardrrr          = ls_card-card_rrr
                           cardrrrab        = ls_card-card_rrr_ab
                           card_peri        = ls_card-card_peri
                           card_peri_ab     = ls_card-card_peri_ab
                           eyeopth          = ls_card-eye_opth
                           eyeopthab        = ls_card-eye_opth_ab
                           otherfind        = ls_card-other_find
                           neexhand         = ls_card-neex_hand
                           neexmental       = ls_card-neex_mental
                           neexgcs          = ls_card-neex_gcs
                           neexeo           = ls_card-neex_eo
                           neexbvr          = ls_card-neex_bvr
                           neexbmr          = ls_card-neex_bmr
                           neexhead         = ls_card-neex_head
                           neexspeech       = ls_card-neex_speech
                           neexcratext      = ls_card-neex_cra_text
                           neexcravalue     = ls_card-neex_cra_value
                           neexmotor        = ls_card-neex_motor
                           neexinvmov       = ls_card-neex_invmov
                           neex_sensor      = ls_card-neex_sensor
                           neexrefdbicep    = ls_card-neex_refd_bicep
                           neexrefdsupina   = ls_card-neex_refd_supina
                           neexrefdtricep   = ls_card-neex_refd_tricep
                           neexrefdknee     = ls_card-neex_refd_knee
                           neexrefdankle    = ls_card-neex_refd_ankle
                           neexrefdclouns   = ls_card-neex_refd_clouns
                           neexrefsplant    = ls_card-neex_refs_plant
                           neexrefsabdom    = ls_card-neex_refs_abdom
                           neexrefpath      = ls_card-neex_refpath
                           neexcoord        = ls_card-neex_coord
                           neexspine        = ls_card-neex_spine
                           neexgait         = ls_card-neex_gait
                           neexperans       = ls_card-neex_per_ans
                           neexmeniirr      = ls_card-neex_meni_irr
                           musgait          = ls_card-mus_gait
                           musstrength      = ls_card-mus_strength
                           mustone          = ls_card-mus_tone
                           diagnosis        = ls_card-diagnosis
                           investigation    = ls_card-investigation
                           medadvice        = ls_card-med_advice
                           hospitalization  = ls_card-hospitalization
                           elos             = ls_card-elos
                           remarks          = ls_card-remarks
                           allergy          = ls_card-allergy
                           others           = ls_card-others
                           fdate            = ls_card-fdate

                       %control  = VALUE #(

                            chiefcomp         = if_abap_behv=>mk-on
                            histprestillness  = if_abap_behv=>mk-on
                            painscreening     = if_abap_behv=>mk-on
                            painscore         = if_abap_behv=>mk-on
                            painmanage        = if_abap_behv=>mk-on
                            zdate             = if_abap_behv=>mk-on
                            ztime             = if_abap_behv=>mk-on
                            medhist           = if_abap_behv=>mk-on
                            famhist           = if_abap_behv=>mk-on
                            sochist           = if_abap_behv=>mk-on
                            currmed           = if_abap_behv=>mk-on
*                            phyhr             = if_abap_behv=>mk-on
*                            phybp             = if_abap_behv=>mk-on
*                            phyresp           = if_abap_behv=>mk-on
*                            physpo2           = if_abap_behv=>mk-on
*                            phyheight         = if_abap_behv=>mk-on
*                            phyweight         = if_abap_behv=>mk-on
*                            phytemp           = if_abap_behv=>mk-on
                            nutrition         = if_abap_behv=>mk-on
                            appearance        = if_abap_behv=>mk-on
                            respeff           = if_abap_behv=>mk-on
                            respeffab         = if_abap_behv=>mk-on
                            respaus           = if_abap_behv=>mk-on
                            respausab         = if_abap_behv=>mk-on
                            respper           = if_abap_behv=>mk-on
                            respperab         = if_abap_behv=>mk-on
                            cardpulse         = if_abap_behv=>mk-on
                            cardpulseab       = if_abap_behv=>mk-on
                            cardrrr           = if_abap_behv=>mk-on
                            cardrrrab         = if_abap_behv=>mk-on
                            card_peri         = if_abap_behv=>mk-on
                            card_peri_ab      = if_abap_behv=>mk-on
                            eyeopth           = if_abap_behv=>mk-on
                            eyeopthab         = if_abap_behv=>mk-on
                            otherfind         = if_abap_behv=>mk-on
                            neexhand          = if_abap_behv=>mk-on
                            neexmental        = if_abap_behv=>mk-on
                            neexgcs           = if_abap_behv=>mk-on
                            neexeo            = if_abap_behv=>mk-on
                            neexbvr           = if_abap_behv=>mk-on
                            neexbmr           = if_abap_behv=>mk-on
                            neexhead          = if_abap_behv=>mk-on
                            neexspeech        = if_abap_behv=>mk-on
                            neexcratext       = if_abap_behv=>mk-on
                            neexcravalue      = if_abap_behv=>mk-on
                            neexmotor         = if_abap_behv=>mk-on
                            neexinvmov        = if_abap_behv=>mk-on
                            neex_sensor       = if_abap_behv=>mk-on
                            neexrefdbicep     = if_abap_behv=>mk-on
                            neexrefdsupina    = if_abap_behv=>mk-on
                            neexrefdtricep    = if_abap_behv=>mk-on
                            neexrefdknee      = if_abap_behv=>mk-on
                            neexrefdankle     = if_abap_behv=>mk-on
                            neexrefdclouns    = if_abap_behv=>mk-on
                            neexrefsplant     = if_abap_behv=>mk-on
                            neexrefsabdom     = if_abap_behv=>mk-on
                            neexrefpath       = if_abap_behv=>mk-on
                            neexcoord         = if_abap_behv=>mk-on
                            neexspine         = if_abap_behv=>mk-on
                            neexgait          = if_abap_behv=>mk-on
                            neexperans        = if_abap_behv=>mk-on
                            neexmeniirr       = if_abap_behv=>mk-on
                            musgait           = if_abap_behv=>mk-on
                            musstrength       = if_abap_behv=>mk-on
                            mustone           = if_abap_behv=>mk-on
                            diagnosis         = if_abap_behv=>mk-on
                            investigation     = if_abap_behv=>mk-on
                            medadvice         = if_abap_behv=>mk-on
                            hospitalization   = if_abap_behv=>mk-on
                            elos              = if_abap_behv=>mk-on
                            remarks           = if_abap_behv=>mk-on
                            allergy           = if_abap_behv=>mk-on
                            fdate             = if_abap_behv=>mk-on
                            others            = if_abap_behv=>mk-on

                       ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_med INTO DATA(ls_med) WITH KEY opdbill = ls_item-opd_bill.

          ls_med-%is_draft  = '01'.
          ls_med-zuid      = wa_data-zuid.
          ls_med-opdbill   = wa_data-opdbill.
          ls_med-slno       = ls_item-slno.
          ls_med-medcinname = ls_item-medcinname.
          ls_med-route      = ls_item-route.
          ls_med-dosage     = ls_item-dosage.
          ls_med-value      = ls_item-value.
          ls_med-duration   = ls_item-duration.
          ls_med-zwhen      = ls_item-zwhen.
          ls_med-note       = ls_item-note.
          ls_med-medcinname = ls_item-medcinname.
          APPEND ls_med TO lt_med.

          CLEAR: ls_med,ls_item.
        ENDLOOP.

        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
          ENTITY zhims_i_neurology_pres
            CREATE BY \_med
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_med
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
****************** Ended by Ravi on 09/Nov/25 ***************************************
  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_neurology_pres.
    DATA reported_patient LIKE LINE OF reported-zhims_i_neurology_pres.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_neurology_pres IN LOCAL MODE
    ENTITY zhims_i_neurology_pres
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_neurology_pres
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_neurology_pres.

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

          APPEND reported_patient  TO reported-zhims_i_neurology_pres.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
