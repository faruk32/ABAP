CLASS lhc_zhims_i_presc_paedia_doc_m DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_presc_paedia_doc_medc~mandatory_field_check.

ENDCLASS.

CLASS lhc_zhims_i_presc_paedia_doc_m IMPLEMENTATION.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_paedia_doc_medc.
    DATA reported_patient LIKE LINE OF reported-zhims_i_presc_paedia_doc_medc.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
    ENTITY zhims_i_presc_paedia_doc_medc
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_paedia_doc_medc
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_presc_paedia_doc_medc.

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

          APPEND reported_patient  TO reported-zhims_i_presc_paedia_doc_medc.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_presc_paedia DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR zhimsiprescpaedia
        RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features FOR zhimsiprescpaedia RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhimsiprescpaedia~print.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescpaedia~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhimsiprescpaedia~system_datetime.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhimsiprescpaedia RESULT result.
    METHODS fetchdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescpaedia~fetchdata.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhimsiprescpaedia~mandatory_field_check.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescpaedia\_med.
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

ENDCLASS.

CLASS lhc_zhims_i_presc_paedia IMPLEMENTATION.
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
  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PEADIA'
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

    READ ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
   ENTITY zhimsiprescpaedia
   ALL  FIELDS
   WITH CORRESPONDING #( keys )
   RESULT DATA(lt_cardiology).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PEADIA'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*  SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'PSYCH_MED'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth_med).
    LOOP AT lt_cardiology ASSIGNING FIELD-SYMBOL(<fs_cardiology>).
      SELECT SINGLE * FROM zpresc_paedia
          WHERE zuid = @<fs_cardiology>-zuid
          AND opd_bill = @<fs_cardiology>-opdbill
          INTO @DATA(peadia_db) .
      APPEND VALUE #( %tky = <fs_cardiology>-%tky
      %field-painscore = COND #( WHEN <fs_cardiology>-painscrn = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-painmanage = COND #( WHEN <fs_cardiology>-painscrn = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-infromoth = COND #( WHEN <fs_cardiology>-infromant = 'OTHER'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-hosstay = COND #( WHEN <fs_cardiology>-hosrequir = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-appsickab = COND #( WHEN <fs_cardiology>-appsick = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-appdysab = COND #( WHEN <fs_cardiology>-appdys = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-apppallorab = COND #( WHEN <fs_cardiology>-apppallor = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-apphydab = COND #( WHEN <fs_cardiology>-apphyd = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-appnutristab = COND #( WHEN <fs_cardiology>-appnutrist = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-gasabdoab = COND #( WHEN <fs_cardiology>-gasabdo = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-gasherniasab = COND #( WHEN <fs_cardiology>-gashernias = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-gasenlaliveab = COND #( WHEN <fs_cardiology>-gasenlalive = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-gasbowelsoab = COND #( WHEN <fs_cardiology>-gasbowelso = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-enmtearsab = COND #( WHEN <fs_cardiology>-enmtears = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-enmtnoseab = COND #( WHEN <fs_cardiology>-enmtnose = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-enmtmouthab = COND #( WHEN <fs_cardiology>-enmtmouth = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-enmtlipsab = COND #( WHEN <fs_cardiology>-enmtlips = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-enmthearab = COND #( WHEN <fs_cardiology>-enmthear = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-cardpulseab = COND #( WHEN <fs_cardiology>-cardpulse = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-cardcvsab = COND #( WHEN <fs_cardiology>-cardcvs = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-cardoedemaab = COND #( WHEN <fs_cardiology>-cardoedema = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-cardclubbab = COND #( WHEN <fs_cardiology>-cardclubb = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-skinrashab = COND #( WHEN <fs_cardiology>-skinrash = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-skinpalpatab = COND #( WHEN <fs_cardiology>-skinpalpat = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-respeffortab = COND #( WHEN <fs_cardiology>-respeffort = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-respausculab = COND #( WHEN <fs_cardiology>-respauscul = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-resppercusab = COND #( WHEN <fs_cardiology>-resppercus = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-birthhisoth = COND #( WHEN <fs_cardiology>-birthhis = 'OTHERS'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-preweeks = COND #( WHEN <fs_cardiology>-birthhis = 'PRETERM'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
             %update = COND #( WHEN ls_auth-updateflag = abap_true OR peadia_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
        %action-edit = COND #( WHEN ls_auth-updateflag = abap_true OR peadia_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #( WHEN ls_auth-deleteflag = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
         %action-print = COND #( WHEN ls_auth-readflag = abap_true
                                   AND <fs_cardiology>-%is_draft = if_abap_behv=>mk-off
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )

       ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD print.

**********************************************************************
*&---------------------------------------------------------------------*
*& Report: Pediatric Prescription Form Processing
*& Description: Processes pediatric medical form data and maps to XML structure
*&              using Simple Transformation for Adobe Form output
*& Notes: Handles ETag for concurrency control, uses unique field names per row
*&        (e.g., app1y, app2y, etc.) to match XML structure
*&---------------------------------------------------------------------*

    " Medical Data Types
    TYPES: BEGIN OF ty_med_head,
             med_head_name TYPE string,
             med_head_rout TYPE string,
             med_head_fre  TYPE string,
             med_head_valu TYPE string,
             med_head_dur  TYPE string,
             med_head_when TYPE string,
           END OF ty_med_head.

    TYPES: BEGIN OF ty_med_item,
             med_name  TYPE string,
             med_route TYPE string,
             med_fre   TYPE string,
             med_valu  TYPE string,
             med_dur   TYPE string,
             med_when  TYPE string,
           END OF ty_med_item.

    TYPES: BEGIN OF ty_note,
             notetxt   TYPE string,
             notevalue TYPE string,
           END OF ty_note.

    " APPEARANCE Row Structure (fields for all rows)
    TYPES: BEGIN OF ty_appearance_row,
             app1y  TYPE string,  " Row1: Sick looking child
             app1n  TYPE string,
             app1ab TYPE string,
             app2y  TYPE string,  " Row2: Dysmorphology / Deformity
             app2n  TYPE string,
             app2ab TYPE string,
             app3y  TYPE string,  " Row3: Poor hydration
             app3n  TYPE string,
             app3ab TYPE string,
             app4y  TYPE string,  " Row4: Pallor
             app4n  TYPE string,
             app4ab TYPE string,
             app5y  TYPE string,  " Row5: Abnormal Nutritional Status
             app5n  TYPE string,
             app5ab TYPE string,
*             ab_appr TYPE string,
           END OF ty_appearance_row.

    " ENT Row Structure (fields for all rows)
    TYPES: BEGIN OF ty_ent_row,
             ear1y  TYPE string,  " Row1: Ears Appear abnormal
             ear1n  TYPE string,
             ear1ab TYPE string,
             ear2y  TYPE string,  " Row2: Nose Appear abnormal
             ear2n  TYPE string,
             ear2ab TYPE string,
             ear3y  TYPE string,  " Row3: Throat/Mouth Appear abnormal
             ear3n  TYPE string,
             ear3ab TYPE string,
             ear4y  TYPE string,  " Row4: Lips, teeth, gums Appear abnormal
             ear4n  TYPE string,
             ear4ab TYPE string,
             ear5y  TYPE string,  " Row5: Abnormal Hearing assessment
             ear5n  TYPE string,
             ear5ab TYPE string,
*             ab_ent TYPE string,
           END OF ty_ent_row.

    " SKIN Row Structure (fields for all rows)
    TYPES: BEGIN OF ty_skin_row,
             skin1y  TYPE string,  " Row1: Rashes/Ulcers/lesions
             skin1n  TYPE string,
             skin1ab TYPE string,
             skin2y  TYPE string,  " Row2: Abnormal Palpation
             skin2n  TYPE string,
             skin2ab TYPE string,
*             skin3y  TYPE string,
*             skin3n  TYPE string,
*             ab_skin TYPE string,
           END OF ty_skin_row.

    " GASTROINTESTINAL Row Structure (fields for all rows)
    TYPES: BEGIN OF ty_gastrointestinal_row,
             gas1y  TYPE string,  " Row1: Abdominal masses/tenderness/Hernias/scars
             gas1n  TYPE string,
             gas1ab TYPE string,
             gas2y  TYPE string,  " Row2: Enlarged liver/spleen
             gas2n  TYPE string,
             gas2ab TYPE string,
             gas3y  TYPE string,  " Row3: Abnormal bowel Sounds
             gas3n  TYPE string,
             gas3ab TYPE string,
*             ab_gastro TYPE string,
           END OF ty_gastrointestinal_row.

    " CARDIOVASCULAR Row Structure (fields for all rows)
    TYPES: BEGIN OF ty_cardiovascular_row,
             card1y  TYPE string,  " Row1: Abnormal Pulses
             card1n  TYPE string,
             card1ab TYPE string,
             card2y  TYPE string,  " Row2: Abnormal CVS Auscultation
             card2n  TYPE string,
             card2ab TYPE string,
             card3y  TYPE string,  " Row3: Peripheral Oedema
             card3n  TYPE string,
             card3ab TYPE string,
             card4y  TYPE string,  " Row4: Cyanosis/Clubbing
             card4n  TYPE string,
             card4ab TYPE string,
*             ab_cardio TYPE string,
           END OF ty_cardiovascular_row.

    " RESPIRATORY Row Structure (fields for all rows)
    TYPES: BEGIN OF ty_respiratory_row,
             resp1y  TYPE string,  " Row1: Abnormal respiratory effort
             resp1n  TYPE string,
             resp1ab TYPE string,
             resp2y  TYPE string,  " Row2: Abnormal auscultation
             resp2n  TYPE string,
             resp2ab TYPE string,
             resp3y  TYPE string,  " Row3: Abnormal percussion
             resp3n  TYPE string,
             resp3ab TYPE string,
*             ab_resp TYPE string,
           END OF ty_respiratory_row.

    " Main Form Structure (aligned with XML template)
    TYPES: BEGIN OF ty_form1,
             opd_bill               TYPE string,
             patname                TYPE string,
             doc_name               TYPE string,
             bill_date              TYPE string,
             pat_age                TYPE string,
             uhid                   TYPE string,
             gender                 TYPE string,
             vist_date              TYPE string,
             payername              TYPE string,
             nopain                 TYPE string,
             pain                   TYPE string,
             pain_score             TYPE string,
             pain_scoretxt          TYPE string,
             pain_m_n               TYPE string,
             pain_m_y               TYPE string,
             past_medi              TYPE string,
             family_hist            TYPE string,
             social_hist            TYPE string,
             current_medi           TYPE string,
             bp                     TYPE string,
             temp                   TYPE string,
             resp                   TYPE string,
             height                 TYPE string,
             weight                 TYPE string,
             hr                     TYPE string,
             rhythm                 TYPE string,
             spo2                   TYPE string,
             phynote                TYPE string,
             appearance_items       TYPE ty_appearance_row,  " Single structure for all rows
             ent_items              TYPE ty_ent_row,        " Single structure for all rows
             skin_items             TYPE ty_skin_row,       " Single structure for all rows
             gastrointestinal_items TYPE ty_gastrointestinal_row,  " Single structure for all rows
             cardiovascular_items   TYPE ty_cardiovascular_row,    " Single structure for all rows
             respiratory_items      TYPE ty_respiratory_row,       " Single structure for all rows
             birth_his              TYPE string,
             birth_pre              TYPE string,
             birthoth               TYPE string,
             immunization           TYPE string,
             nutrition              TYPE string,
             chiefvalue             TYPE string,
             present_val            TYPE string,
             allergy                TYPE string,
             devlop_his             TYPE string,
             progonosis             TYPE string,
             nutri_good             TYPE string,
             nuyes                  TYPE string,
             nuno                   TYPE string,
             informant              TYPE string,
             infdate                TYPE string,
             diff_dio               TYPE string,
             inv_plan               TYPE string,
             main_treat             TYPE string,
             oth_find               TYPE string,
             hr_yes                 TYPE string,
             hr_no                  TYPE string,
             elos                   TYPE string,
             follow_date            TYPE string,
             ab_appr                TYPE string,
             ab_ent                 TYPE string,
             ab_skin                TYPE string,
             ab_gastro              TYPE string,
             ab_cardio              TYPE string,
             ab_resp                TYPE string,
             remarks                TYPE string,
             curr_date              TYPE string,
             curr_time              TYPE string,
             signature              TYPE zattach,
             pdfd                   TYPE string,
             med_head               TYPE TABLE OF ty_med_head WITH NON-UNIQUE DEFAULT KEY,
             med_item               TYPE TABLE OF ty_med_item WITH NON-UNIQUE DEFAULT KEY,
             note                   TYPE TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             docname2               TYPE string,
             doc_degree             TYPE string,
             doc_reg                TYPE string,
           END OF ty_form1.

    " Data Declarations
    DATA: wa_xml       TYPE ty_form1,
          it_xml       TYPE TABLE OF ty_form1,
          wa_meditem   TYPE ty_med_item,
          it_meditem   TYPE TABLE OF ty_med_item,
          wa_medhead   TYPE ty_med_head,
          it_medhead   TYPE TABLE OF ty_med_head,
          wa_note      TYPE ty_note,
          it_note      TYPE TABLE OF ty_note,
          lv_cdate     TYPE sy-datum,
          lv_dob       TYPE sy-datum,
          e_years      TYPE i,
          e_months     TYPE i,
          e_days       TYPE i,
          lv_age       TYPE string,
          lv_ageunit   TYPE string,
          lv_gender    TYPE string,
          lv_error_msg TYPE string.

*&---------------------------------------------------------------------*
*& Main Processing Logic
*&---------------------------------------------------------------------*

    TRY.
        " Read Primary Entity Data with ETag handling
        READ ENTITIES OF zhims_i_presc_paedia
          ENTITY zhimsiprescpaedia
          ALL FIELDS WITH CORRESPONDING #( keys )
          RESULT DATA(it_nursing)
          FAILED failed
          REPORTED reported.
    ENDTRY.

*  IF failed IS NOT INITIAL.
*    READ TABLE reported-zhimsiprescpaedia INTO DATA(ls_reported) INDEX 1.
*    lv_error_msg = ls_reported-message.
*    MESSAGE lv_error_msg TYPE 'E' DISPLAY LIKE 'I'.
*    RETURN.
*  ENDIF.

    " Read Associated Medical Data
    READ ENTITIES OF zhims_i_presc_paedia
      ENTITY zhimsiprescpaedia BY \_med
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(it_med_pdf)
      FAILED DATA(failed_med)
      REPORTED DATA(reported_med).

*  IF failed_med IS NOT INITIAL.
*    READ TABLE reported_med-zhimsiprescpaedia\_med INTO DATA(ls_reported_med) INDEX 1.
*    lv_error_msg = ls_reported_med-message.
*    MESSAGE lv_error_msg TYPE 'E' DISPLAY LIKE 'I'.
*    RETURN.
*  ENDIF.

*  Start changes by Ishani Jana

    IF it_nursing IS NOT INITIAL.

      " Get patient registration details
      SELECT
        FROM zpatient_reg
      FIELDS customerid,
             zloc_detl
     FOR ALL ENTRIES IN @it_nursing
       WHERE customerid = @it_nursing-patientid
        INTO TABLE @DATA(lt_patient_reg).

    ENDIF.

* End changes by Ishani Jana

    LOOP AT it_nursing INTO DATA(wa_nurse).
      " Clear work area for new record
      CLEAR: wa_xml, wa_xml-appearance_items, wa_xml-ent_items, wa_xml-skin_items,
             wa_xml-gastrointestinal_items, wa_xml-cardiovascular_items, wa_xml-respiratory_items.

      " Get related master data
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station
        WHERE opdbill = @wa_nurse-opdbill
        INTO @DATA(ls_nurs_detl).
      IF sy-subrc <> 0.
        CLEAR ls_nurs_detl.
      ENDIF.

      SELECT SINGLE * FROM zopd_bill
        WHERE opd_bill = @wa_nurse-opdbill
        INTO @DATA(ls_payer).
      IF sy-subrc <> 0.
        CLEAR ls_payer.
      ENDIF.

      SELECT SINGLE * FROM zclinic_book
        WHERE opd_id = @wa_nurse-opdbill
        AND doctorid = @wa_nurse-doctorid
        INTO @DATA(ls_clinic).
      IF sy-subrc <> 0.
        CLEAR ls_clinic.
      ENDIF.

      " Get patient information
      SELECT SINGLE ztitle, zfname , zmname, zlname, zage, zage_unit, zgender, zdob
        FROM zhims_i_patient_reg
        WHERE customerid = @wa_nurse-patientid
        INTO ( @DATA(lv_title), @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname), @lv_age, @lv_ageunit, @lv_gender, @lv_dob ).
      IF sy-subrc <> 0.
        CLEAR: lv_age, lv_ageunit, lv_gender, lv_dob.
      ENDIF.

      " Calculate patient age
      lv_cdate = sy-datum.
      IF lv_dob IS NOT INITIAL.
        DATA(lv_age_days) = lv_cdate - lv_dob.
        e_years = lv_age_days DIV 365.
        DATA(remaining_days) = lv_age_days MOD 365.
        e_months = remaining_days DIV 30.
        e_days = remaining_days MOD 30.

        IF e_years > 0.
          wa_xml-pat_age = |{ e_years } Year(s) { e_months } Month(s) { e_days } Day(s)|.
        ELSEIF e_months > 0.
          wa_xml-pat_age = |{ e_months } Month(s) { e_days } Day(s)|.
        ELSE.
          wa_xml-pat_age = |{ e_days } Day(s)|.
        ENDIF.
      ELSEIF lv_age IS NOT INITIAL.
        SHIFT lv_age LEFT DELETING LEADING '0'.
        wa_xml-pat_age = |{ lv_age } { lv_ageunit }|.
      ELSE.
        wa_xml-pat_age = 'Unknown'.
      ENDIF.

      " Basic patient information
      wa_xml-opd_bill    = wa_nurse-opdbill.
      CONCATENATE lv_title lv_fname lv_mname lv_lname INTO wa_xml-patname SEPARATED BY space.
*      wa_xml-patname     = ls_payer-pat_name.
      wa_xml-doc_name    = ls_clinic-docname.
      wa_xml-bill_date   = ls_payer-zdate.
      wa_xml-uhid        = wa_nurse-patientid.
      wa_xml-gender      = lv_gender.
      wa_xml-vist_date   = ls_clinic-book_date.
      wa_xml-payername   = ls_payer-payername.

      " Clinical information
      wa_xml-chiefvalue  = wa_nurse-chiefcomp.
      wa_xml-present_val = wa_nurse-histprstill.
      wa_xml-allergy     = wa_nurse-allergy.
      wa_xml-nutrition   = wa_nurse-nutition.
      wa_xml-infdate     = wa_nurse-zdate.

      " Handle informant
      IF wa_nurse-infromant = 'OTHER'.
        wa_xml-informant = wa_nurse-infromoth.
      ELSE.
        wa_xml-informant = wa_nurse-infromant.
      ENDIF.

      " Birth history
      wa_xml-birth_his = wa_nurse-birthhis.
      IF wa_nurse-birthhis = 'PRETERM'.
        wa_xml-birth_pre = |{ wa_nurse-preweeks } Week(s)|.
      ELSEIF wa_nurse-birthhis = 'OTHERS'.
        wa_xml-birthoth = wa_nurse-birthhisoth.
      ENDIF.

      wa_xml-immunization = wa_nurse-immunization.
      wa_xml-devlop_his   = wa_nurse-develop_his.
      wa_xml-progonosis  = wa_nurse-prognosis.
      wa_xml-nutri_good    = wa_nurse-nutrition.

      " Pain assessment
      IF wa_nurse-painscrn = 'YES'.
        wa_xml-nopain = '0'.
        wa_xml-pain = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score = wa_nurse-painscore.
        IF wa_nurse-painmanage = 'YES'.
          wa_xml-pain_m_n = '0'.
          wa_xml-pain_m_y = '1'.
        ELSEIF wa_nurse-painmanage = 'NO'.
          wa_xml-pain_m_n = '1'.
          wa_xml-pain_m_y = '0'.
        ENDIF.
      ELSEIF wa_nurse-painscrn = 'NO'.
        wa_xml-nopain = '1'.
        wa_xml-pain = '0'.
      ENDIF.

      " Medical history
      wa_xml-past_medi   = wa_nurse-pastmedhist.
      wa_xml-family_hist = wa_nurse-familyhist.
      wa_xml-social_hist = wa_nurse-socialhist.
      wa_xml-current_medi = wa_nurse-currmedi.

      " Vital signs
      wa_xml-hr     = wa_nurse-phyhr.
      wa_xml-bp     = wa_nurse-phybp.
      wa_xml-resp   = wa_nurse-phyresp.
      wa_xml-spo2   = wa_nurse-physpo2.
      wa_xml-height = wa_nurse-phyheight.
      wa_xml-weight = wa_nurse-phyweight.
      wa_xml-temp   = wa_nurse-phytemp.
      wa_xml-nuyes  = wa_nurse-nutrition.
      wa_xml-phynote = wa_nurse-phynote.

      " Nutrition status
*      IF wa_nurse-nutition = 'YES'.
*        wa_xml-nuno = '0'.
*        wa_xml-nuyes = '1'.
*      ELSEIF wa_nurse-nutition = 'NO'.
*        wa_xml-nuno = '1'.
*        wa_xml-nuyes = '0'.
*      ENDIF.

      " Clinical assessment
      wa_xml-pdfd   = wa_nurse-diagnosis.
      wa_xml-inv_plan   = wa_nurse-treatinves.
      wa_xml-main_treat = wa_nurse-treatmain.
      wa_xml-oth_find   = wa_nurse-otherfind.
      wa_xml-follow_date = wa_nurse-followdate.

      " Hospital requirement
      IF wa_nurse-hosrequir = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = wa_nurse-hosstay.
      ELSEIF wa_nurse-hosrequir = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      " Document information
      wa_xml-curr_date = |{ sy-datum DATE = USER }|.
      wa_xml-curr_time = |{ sy-uzeit TIME = USER }|.
      wa_xml-remarks = wa_nurse-remarks.

      "*&---------------------------------------------------------------------*
      "*& Physical Examination - APPEARANCE Table
      "*&---------------------------------------------------------------------*
      DATA: lv_ab_findings TYPE string.

      " Row1 - Sick looking child
      IF wa_nurse-appsick = 'YES'.
        wa_xml-appearance_items-app1y = 'YES'.
        wa_xml-appearance_items-app1ab = wa_nurse-appsickab.
      ELSEIF wa_nurse-appsick = 'NO'.
        wa_xml-appearance_items-app1n = 'NO'.
      ENDIF.

      " Row2 - Dysmorphology / Deformity
      IF wa_nurse-appdys = 'YES'.
        wa_xml-appearance_items-app2y = 'YES'.
        wa_xml-appearance_items-app2ab = wa_nurse-appdysab.
      ELSEIF wa_nurse-appdys = 'NO'.
        wa_xml-appearance_items-app2n = 'NO'.
      ENDIF.

      " Row3 - Poor hydration
      IF wa_nurse-apphyd = 'YES'.
        wa_xml-appearance_items-app3y = 'YES'.
        wa_xml-appearance_items-app3ab = wa_nurse-apphydab.
      ELSEIF wa_nurse-apphyd = 'NO'.
        wa_xml-appearance_items-app3n = 'NO'.
      ENDIF.

      " Row4 - Pallor
      IF wa_nurse-apppallor = 'YES'.
        wa_xml-appearance_items-app4y = 'YES'.
        wa_xml-appearance_items-app4ab = wa_nurse-apppallorab.
      ELSEIF wa_nurse-apppallor = 'NO'.
        wa_xml-appearance_items-app4n = 'NO'.
      ENDIF.

      " Row5 - Abnormal Nutritional Status
      IF wa_nurse-appnutrist = 'YES'.
        wa_xml-appearance_items-app5y = 'YES'.
        wa_xml-appearance_items-app5ab = wa_nurse-appnutristab.
      ELSEIF wa_nurse-appnutrist = 'NO'.
        wa_xml-appearance_items-app5n = 'NO'.
      ENDIF.

      " Build abnormal appearance findings
      CLEAR: lv_ab_findings.
      IF wa_nurse-appsickab IS NOT INITIAL.
        lv_ab_findings = |Sick: { wa_nurse-appsickab }|.
      ENDIF.
      IF wa_nurse-appdysab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Dysmorphology: { wa_nurse-appdysab }|.
        ELSE.
          lv_ab_findings = |Dysmorphology: { wa_nurse-appdysab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-apphydab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Hydration: { wa_nurse-apphydab }|.
        ELSE.
          lv_ab_findings = |Hydration: { wa_nurse-apphydab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-apppallorab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Pallor: { wa_nurse-apppallorab }|.
        ELSE.
          lv_ab_findings = |Pallor: { wa_nurse-apppallorab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-appnutristab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Nutritional: { wa_nurse-appnutristab }|.
        ELSE.
          lv_ab_findings = |Nutritional: { wa_nurse-appnutristab }|.
        ENDIF.
      ENDIF.
      wa_xml-ab_appr = lv_ab_findings.

      "*&---------------------------------------------------------------------*
      "*& Physical Examination - ENT Table
      "*&---------------------------------------------------------------------*
      CLEAR: lv_ab_findings.

      " Row1 - Ears Appear abnormal
      IF wa_nurse-enmtears = 'YES'.
        wa_xml-ent_items-ear1y = 'YES'.
        wa_xml-ent_items-ear1ab = wa_nurse-enmtearsab.
      ELSEIF wa_nurse-enmtears = 'NO'.
        wa_xml-ent_items-ear1n = 'NO'.
      ENDIF.

      " Row2 - Nose Appear abnormal
      IF wa_nurse-enmtnose = 'YES'.
        wa_xml-ent_items-ear2y = 'YES'.
        wa_xml-ent_items-ear2ab = wa_nurse-enmtnoseab.
      ELSEIF wa_nurse-enmtnose = 'NO'.
        wa_xml-ent_items-ear2n = 'NO'.
      ENDIF.

      " Row3 - Throat/Mouth Appear abnormal
      IF wa_nurse-enmtmouth = 'YES'.
        wa_xml-ent_items-ear3y = 'YES'.
        wa_xml-ent_items-ear3ab = wa_nurse-enmtmouthab.
      ELSEIF wa_nurse-enmtmouth = 'NO'.
        wa_xml-ent_items-ear3n = 'NO'.
      ENDIF.

      " Row4 - Lips, teeth, gums Appear abnormal
      IF wa_nurse-enmtlips = 'YES'.
        wa_xml-ent_items-ear4y = 'YES'.
        wa_xml-ent_items-ear4ab = wa_nurse-enmtlipsab.
      ELSEIF wa_nurse-enmtlips = 'NO'.
        wa_xml-ent_items-ear4n = 'NO'.
      ENDIF.

      " Row5 - Abnormal Hearing assessment
      IF wa_nurse-enmthear = 'YES'.
        wa_xml-ent_items-ear5y = 'YES'.
        wa_xml-ent_items-ear5ab = wa_nurse-enmthearab.
      ELSEIF wa_nurse-enmthear = 'NO'.
        wa_xml-ent_items-ear5n = 'NO'.
      ENDIF.

      " Build ENT abnormal findings
      IF wa_nurse-enmtearsab IS NOT INITIAL.
        lv_ab_findings = |Ears: { wa_nurse-enmtearsab }|.
      ENDIF.
      IF wa_nurse-enmtnoseab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Nose: { wa_nurse-enmtnoseab }|.
        ELSE.
          lv_ab_findings = |Nose: { wa_nurse-enmtnoseab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-enmtmouthab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Throat: { wa_nurse-enmtmouthab }|.
        ELSE.
          lv_ab_findings = |Throat: { wa_nurse-enmtmouthab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-enmtlipsab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Lips/Teeth/Gum: { wa_nurse-enmtlipsab }|.
        ELSE.
          lv_ab_findings = |Lips/Teeth/Gum: { wa_nurse-enmtlipsab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-enmthearab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Hearing: { wa_nurse-enmthearab }|.
        ELSE.
          lv_ab_findings = |Hearing: { wa_nurse-enmthearab }|.
        ENDIF.
      ENDIF.
      wa_xml-ab_ent = lv_ab_findings.

      "*&---------------------------------------------------------------------*
      "*& Physical Examination - SKIN Table
      "*&---------------------------------------------------------------------*
      CLEAR: lv_ab_findings.

      " Row1 - Rashes/Ulcers/lesions
      IF wa_nurse-skinrash = 'YES'.
        wa_xml-skin_items-skin1y = 'YES'.
        wa_xml-skin_items-skin1ab = wa_nurse-skinrashab.
      ELSEIF wa_nurse-skinrash = 'NO'.
        wa_xml-skin_items-skin1n = 'NO'.
      ENDIF.

      " Row2 - Abnormal Palpation
      IF wa_nurse-skinpalpat = 'YES'.
        wa_xml-skin_items-skin2y = 'YES'.
        wa_xml-skin_items-skin2ab = wa_nurse-skinpalpatab.
      ELSEIF wa_nurse-skinpalpat = 'NO'.
        wa_xml-skin_items-skin2n = 'NO'.
      ENDIF.

      " Build skin abnormal findings
      IF wa_nurse-skinrashab IS NOT INITIAL.
        lv_ab_findings = |Rashes/Ulcers/Lesions: { wa_nurse-skinrashab }|.
      ENDIF.
      IF wa_nurse-skinpalpatab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Abnormal Palpation: { wa_nurse-skinpalpatab }|.
        ELSE.
          lv_ab_findings = |Abnormal Palpation: { wa_nurse-skinpalpatab }|.
        ENDIF.
      ENDIF.
      wa_xml-ab_skin = lv_ab_findings.

      "*&---------------------------------------------------------------------*
      "*& Physical Examination - GASTROINTESTINAL Table
      "*&---------------------------------------------------------------------*
      CLEAR: lv_ab_findings.

      " Row1 - Abdominal masses/tenderness/Hernias/scars
      IF wa_nurse-gasabdo = 'YES'.
        wa_xml-gastrointestinal_items-gas1y = 'YES'.
        wa_xml-gastrointestinal_items-gas1ab = wa_nurse-gasabdoab.
      ELSEIF wa_nurse-gasabdo = 'NO'.
        wa_xml-gastrointestinal_items-gas1n = 'NO'.
      ENDIF.

      " Row2 - Enlarged liver/spleen
      IF wa_nurse-gashernias = 'YES'.
        wa_xml-gastrointestinal_items-gas2y = 'YES'.
        wa_xml-gastrointestinal_items-gas2ab = wa_nurse-gasherniasab.
      ELSEIF wa_nurse-gashernias = 'NO'.
        wa_xml-gastrointestinal_items-gas2n = 'NO'.
      ENDIF.

      " Row3 - Abnormal bowel Sounds
      IF wa_nurse-gasenlalive = 'YES'.
        wa_xml-gastrointestinal_items-gas3y = 'YES'.
        wa_xml-gastrointestinal_items-gas3ab = wa_nurse-gasenlaliveab.
      ELSEIF wa_nurse-gasenlalive = 'NO'.
        wa_xml-gastrointestinal_items-gas3n = 'NO'.
      ENDIF.

      " Build gastrointestinal abnormal findings
      IF wa_nurse-gasabdoab IS NOT INITIAL.
        lv_ab_findings = |Abdominal masses/tenderness/Hernias/scars: { wa_nurse-gasabdoab }|.
      ENDIF.
      IF wa_nurse-gasherniasab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Enlarged liver/spleen: { wa_nurse-gasherniasab }|.
        ELSE.
          lv_ab_findings = |Enlarged liver/spleen: { wa_nurse-gasherniasab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-gasenlaliveab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Abnormal bowel Sounds: { wa_nurse-gasenlaliveab }|.
        ELSE.
          lv_ab_findings = |Abnormal bowel Sounds: { wa_nurse-gasenlaliveab }|.
        ENDIF.
      ENDIF.
      wa_xml-ab_gastro = lv_ab_findings.

      "*&---------------------------------------------------------------------*
      "*& Physical Examination - CARDIOVASCULAR Table
      "*&---------------------------------------------------------------------*
      CLEAR: lv_ab_findings.

      " Row1 - Abnormal Pulses
      IF wa_nurse-cardpulse = 'YES'.
        wa_xml-cardiovascular_items-card1y = 'YES'.
        wa_xml-cardiovascular_items-card1ab = wa_nurse-cardpulseab.
      ELSEIF wa_nurse-cardpulse = 'NO'.
        wa_xml-cardiovascular_items-card1n = 'NO'.
      ENDIF.

      " Row2 - Abnormal CVS Auscultation
      IF wa_nurse-cardcvs = 'YES'.
        wa_xml-cardiovascular_items-card2y = 'YES'.
        wa_xml-cardiovascular_items-card2ab = wa_nurse-cardcvsab.
      ELSEIF wa_nurse-cardcvs = 'NO'.
        wa_xml-cardiovascular_items-card2n = 'NO'.
      ENDIF.

      " Row3 - Peripheral Oedema
      IF wa_nurse-cardoedema = 'YES'.
        wa_xml-cardiovascular_items-card3y = 'YES'.
        wa_xml-cardiovascular_items-card3ab = wa_nurse-cardoedemaab.
      ELSEIF wa_nurse-cardoedema = 'NO'.
        wa_xml-cardiovascular_items-card3n = 'NO'.
      ENDIF.

      " Row4 - Cyanosis/Clubbing
      IF wa_nurse-cardclubb = 'YES'.
        wa_xml-cardiovascular_items-card4y = 'YES'.
        wa_xml-cardiovascular_items-card4ab = wa_nurse-cardclubbab.
      ELSEIF wa_nurse-cardclubb = 'NO'.
        wa_xml-cardiovascular_items-card4n = 'NO'.
      ENDIF.

      " Build cardiovascular abnormal findings
      IF wa_nurse-cardpulseab IS NOT INITIAL.
        lv_ab_findings = |Abnormal Pulses: { wa_nurse-cardpulseab }|.
      ENDIF.
      IF wa_nurse-cardcvsab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Abnormal CVS Auscultation: { wa_nurse-cardcvsab }|.
        ELSE.
          lv_ab_findings = |Abnormal CVS Auscultation: { wa_nurse-cardcvsab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-cardoedemaab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Peripheral Oedema: { wa_nurse-cardoedemaab }|.
        ELSE.
          lv_ab_findings = |Peripheral Oedema: { wa_nurse-cardoedemaab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-cardclubbab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Cyanosis/Clubbing: { wa_nurse-cardclubbab }|.
        ELSE.
          lv_ab_findings = |Cyanosis/Clubbing: { wa_nurse-cardclubbab }|.
        ENDIF.
      ENDIF.
      wa_xml-ab_cardio = lv_ab_findings.

      "*&---------------------------------------------------------------------*
      "*& Physical Examination - RESPIRATORY Table
      "*&---------------------------------------------------------------------*
      CLEAR: lv_ab_findings.

      " Row1 - Abnormal respiratory effort
      IF wa_nurse-respeffort = 'YES'.
        wa_xml-respiratory_items-resp1y = 'YES'.
        wa_xml-respiratory_items-resp1ab = wa_nurse-respeffortab.
      ELSEIF wa_nurse-respeffort = 'NO'.
        wa_xml-respiratory_items-resp1n = 'NO'.
      ENDIF.

      " Row2 - Abnormal auscultation
      IF wa_nurse-respauscul = 'YES'.
        wa_xml-respiratory_items-resp2y = 'YES'.
        wa_xml-respiratory_items-resp2ab = wa_nurse-respausculab.
      ELSEIF wa_nurse-respauscul = 'NO'.
        wa_xml-respiratory_items-resp2n = 'NO'.
      ENDIF.

      " Row3 - Abnormal percussion
      IF wa_nurse-resppercus = 'YES'.
        wa_xml-respiratory_items-resp3y = 'YES'.
        wa_xml-respiratory_items-resp3ab = wa_nurse-resppercusab.
      ELSEIF wa_nurse-resppercus = 'NO'.
        wa_xml-respiratory_items-resp3n = 'NO'.
      ENDIF.

      " Build respiratory abnormal findings
      IF wa_nurse-respeffortab IS NOT INITIAL.
        lv_ab_findings = |Abnormal respiratory effort: { wa_nurse-respeffortab }|.
      ENDIF.
      IF wa_nurse-respausculab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Abnormal auscultation: { wa_nurse-respausculab }|.
        ELSE.
          lv_ab_findings = |Abnormal auscultation: { wa_nurse-respausculab }|.
        ENDIF.
      ENDIF.
      IF wa_nurse-resppercusab IS NOT INITIAL.
        IF lv_ab_findings IS NOT INITIAL.
          lv_ab_findings = |{ lv_ab_findings }{ cl_abap_char_utilities=>newline }Abnormal percussion: { wa_nurse-resppercusab }|.
        ELSE.
          lv_ab_findings = |Abnormal percussion: { wa_nurse-resppercusab }|.
        ENDIF.
      ENDIF.
      wa_xml-ab_resp = lv_ab_findings.

      "*&---------------------------------------------------------------------*
      "*& Medication Processing
      "*&---------------------------------------------------------------------*
      CLEAR: it_meditem, it_medhead, it_note.
      DATA: note_flag TYPE i VALUE 1.

      SORT it_med_pdf BY slno ASCENDING.

      LOOP AT it_med_pdf
      INTO DATA(wa_med_pdf)
      WHERE opdbill = wa_nurse-opdbill.
        IF note_flag = 1.
          CLEAR: wa_medhead.
          wa_medhead-med_head_name = 'Medicine Name'.
          wa_medhead-med_head_rout = 'Route'.
          wa_medhead-med_head_fre = 'Dosage'.
          wa_medhead-med_head_valu = 'Value'.
          wa_medhead-med_head_dur = 'Duration'.
          wa_medhead-med_head_when = 'When'.
          APPEND wa_medhead TO it_medhead.
          note_flag = 2.
        ENDIF.

        CLEAR: wa_meditem.
        wa_meditem-med_name = wa_med_pdf-medcinname.
        wa_meditem-med_when = wa_med_pdf-zwhen.
        wa_meditem-med_route = wa_med_pdf-route.
        wa_meditem-med_valu = wa_med_pdf-value.
        wa_meditem-med_dur = wa_med_pdf-duration.
        wa_meditem-med_fre = wa_med_pdf-dosage.
*        APPEND wa_meditem TO it_meditem.

        IF wa_med_pdf-note IS NOT INITIAL.
          CLEAR: wa_note.
          IF sy-tabix = 1.
            wa_note-notetxt = 'NOTE :'.
          ENDIF.
          wa_note-notevalue = |{ wa_med_pdf-medcinname }: { wa_med_pdf-note }|.
          APPEND wa_note TO it_note.
        ENDIF.
        APPEND wa_meditem TO it_meditem.
      ENDLOOP.

*      wa_xml-med_head = it_medhead.
*      wa_xml-med_item = it_meditem.
*      wa_xml-note = it_note.

      MOVE-CORRESPONDING it_meditem    TO wa_xml-med_item.
      MOVE-CORRESPONDING it_note TO wa_xml-note.

      "*&---------------------------------------------------------------------*
      "*& Doctor Information
      "*&---------------------------------------------------------------------*
      SELECT SINGLE * FROM zdoctor_sign
        WHERE doctoruserid = @wa_nurse-zcreatedby
        INTO @DATA(ls_user).
      IF sy-subrc = 0.
        wa_xml-signature = ls_user-attachment.

        SELECT SINGLE * FROM zvh_doctors
          WHERE doctorid = @ls_user-doctorid
          INTO @DATA(ls_doc_details).
        IF sy-subrc = 0.
          wa_xml-doc_degree = ls_doc_details-doctordegree.
          wa_xml-doc_reg = ls_doc_details-doctorreg.
        ENDIF.
      ENDIF.

      wa_xml-docname2 = ls_clinic-docname.

      " Append to final XML table
      APPEND wa_xml TO it_xml.
*  ENDLOOP.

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

      DATA: rs_form TYPE ty_form_body.
      DATA: rs_template TYPE ty_template_body.


      DATA: ls_cookies TYPE if_web_http_request=>cookies .
      DATA: base64encoder TYPE REF TO cl_web_http_utility.
      DATA(demo_mode) = abap_false.

      DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
      DATA tpuser TYPE string.
      DATA tppassword TYPE string.
      DATA temp_keys LIKE keys.
*    DATA: LV_CDATE TYPE DATUM .

*    DATA: E_MONTHS TYPE I,
*          E_DAYS   TYPE I,
*          E_YEARS  TYPE I,
*          E_YEAR   TYPE STRING,
*          E_MONTH  TYPE STRING,
*          E_DAY    TYPE STRING.
      TRY.
          DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
**********************************************************************


**********************************************************************
      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
*      CALL TRANSFORMATION ZOPD_DOC_PRESC_PAEDIATRIC SOURCE ROOT = WA_XML  RESULT XML LO_XML_CONV2.
      CALL TRANSFORMATION zdoc_presc_paediatric_transf SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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

*        DATA lv_form_name TYPE string.

      " Read location details of patient
      DATA(lv_loc_detl) = VALUE #( lt_patient_reg[ customerid = wa_nurse-patientid ]-zloc_detl OPTIONAL ).

      " Prepare form name based on location
      DATA(lv_form_name) = COND string( WHEN lv_loc_detl = 'KOLKATA'
                                         THEN 'ZOPD_DOC_PRESC_PAEDIATRIC'
                                        WHEN lv_loc_detl = 'SILIGURI'
                                         THEN 'ZSL_PAEDIATRIC' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC_PAEDIATRIC' ).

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
     cl_http_destination_provider=>create_by_url( lv_endpoint2 ).
*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC_PAEDIATRIC/templates/ZOPD_DOC_PRESC_PAEDIATRIC' ).

          CLEAR lv_endpoint2.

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
      MODIFY ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
      ENTITY zhimsiprescpaedia
      UPDATE FIELDS ( attachment mimetype filename  )
      WITH CORRESPONDING #( it_nursing )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).
    ENDLOOP.

    FREE lt_patient_reg.            " Added by Ishani Jana

  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
       ENTITY zhimsiprescpaedia ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).

      MODIFY ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
      ENTITY zhimsiprescpaedia
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phytemp phyresp phyheight phyweight phynote painscore )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname      = ls_pat_detl-patientname
                      gender           = ls_pat_detl-gender
                      patientid        = ls_pat_detl-patientid
                      opddate          = ls_pat_detl-opddate
                      doctorname       = ls_pat_detl-doctorname
                      doctorid         = ls_pat_detl-doctorid
                      age              = ls_pat_detl-age
                      ageunit         = ls_pat_detl-age_unit
                      payername        = ls_pat_detl-payername
                      phybp           =  ls_nur_detl-bodypres
                      phytemp         =  ls_nur_detl-bodytemp
                      phyresp         =  ls_nur_detl-resprate
                      phyheight       =  ls_nur_detl-height
                      phyweight       =  ls_nur_detl-weight
*                      phy_pulse        =  ls_nur_detl-pulse
*                      phy_rhythm       =  ls_nur_detl-resprate
                     phynote          = ls_nur_detl-emrnote
                     painscore        = ls_nur_detl-painscore
                  %control  = VALUE #(
                      patientname      = if_abap_behv=>mk-on
                      gender           = if_abap_behv=>mk-on
                      patientid        = if_abap_behv=>mk-on
                      opddate          = if_abap_behv=>mk-on
                      doctorname       = if_abap_behv=>mk-on
                      doctorid         = if_abap_behv=>mk-on
                      age              = if_abap_behv=>mk-on
                      ageunit         = if_abap_behv=>mk-on
                      payername        = if_abap_behv=>mk-on
                      phybp           = if_abap_behv=>mk-on
                      phytemp         = if_abap_behv=>mk-on
                      phyresp         = if_abap_behv=>mk-on
                      phyheight       = if_abap_behv=>mk-on
                      phyweight       = if_abap_behv=>mk-on
                      phynote         = if_abap_behv=>mk-on
                      painscore       = if_abap_behv=>mk-on
*                      phypulse        = if_abap_behv=>m7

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
    READ ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
      ENTITY zhimsiprescpaedia ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
      ENTITY zhimsiprescpaedia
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

    SELECT opdbill, slno, zuid FROM zpaediat_medc_dt
      FOR ALL ENTRIES IN @entities
      WHERE opdbill = @entities-opdbill
      AND zuid = @entities-zuid
       INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
************
    DATA lv_m TYPE zopd_doc_ser-slno.
************
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key).
      SELECT MAX( slno ) FROM zpaediat_medc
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
*************************
        IF lt_tab IS NOT INITIAL.
          ls_item-slno = lv_itemno.
        ELSE.
          lv_m = lv_m + 1.
          ls_item-slno = lv_m.
        ENDIF.
************************
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_presc_paedia_doc_medc.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.
*****************************Created by Ravi Date : 7/Nov/25***Modified 20/Nov/25***************
  METHOD fetchdata.
    READ ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
    ENTITY zhimsiprescpaedia
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-prevdata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zpresc_paedia
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
        ENTITY zhimsiprescpaedia BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_med).


        SELECT * FROM zpaediat_medc
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
           ENTITY zhimsiprescpaedia
           UPDATE FIELDS ( chiefcomp histprstill zdate infromant infromoth birthhis preweeks birthhisoth immunization
                           develop_his nutition allergy painscrn painscore painmanage pastmedhist familyhist socialhist
                           currmedi
                           nutrition remarks appsick appsickab
                           appdys appdysab apphyd apphydab apppallor apppallorab appnutrist appnutristab gasabdo gasabdoab
                           gashernias gasherniasab gasenlalive gasenlaliveab gasbowelso gasbowelsoab enmtears enmtearsab
                           enmtnose enmtnoseab enmtmouth enmtmouthab enmtlips enmtlipsab enmthear enmthearab cardpulse
                           cardpulseab cardcvs cardcvsab cardoedema cardoedemaab cardclubb cardclubbab skinrash skinrashab
                           skinpalpat skinpalpatab respeffort respeffortab respauscul respausculab resppercus resppercusab
                           otherfind diagnosis treatinves treatmain hosrequir hosstay ztime followdate  )

           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft
                           chiefcomp       = ls_card-chief_comp
                           histprstill     = ls_card-hist_prst_ill
                           allergy         = ls_card-allergy
                           painscrn        = ls_card-pain_scrn
                           painscore       = ls_card-pain_score
                           painmanage      = ls_card-pain_manage
                           pastmedhist     = ls_card-past_med_hist
                           familyhist      = ls_card-family_hist
                           socialhist      = ls_card-social_hist
                           currmedi        = ls_card-curr_medi
*                           PhyHr           = ls_card-phy_hr
*                           PhyBp           = ls_card-phy_bp
*                           PhyResp         = ls_card-phy_resp
*                           PhySpo2         = ls_card-phy_spo2
*                           PhyHeight       = ls_card-phy_height
*                           PhyWeight       = ls_card-phy_weight
*                           PhyTemp         = ls_card-phy_temp
                           nutrition       = ls_card-nutrition
                           remarks         = ls_card-remarks
                           appsick         = ls_card-app_sick
                           appsickab       = ls_card-app_sick_ab
                           appdys          = ls_card-app_dys
                           appdysab        = ls_card-app_dys_ab
                           apphyd          = ls_card-app_hyd
                           apphydab        = ls_card-app_hyd_ab
                           apppallor       = ls_card-app_pallor
                           apppallorab     = ls_card-app_pallor_ab
                           appnutrist      = ls_card-app_nutri_st
                           appnutristab    = ls_card-app_nutri_st_ab
                           gasabdo         = ls_card-gas_abdo
                           gasabdoab       = ls_card-gas_abdo_ab
                           gashernias      = ls_card-gas_hernias
                           gasherniasab    = ls_card-gas_hernias_ab
                           gasenlalive     = ls_card-gas_enla_live
                           gasenlaliveab   = ls_card-gas_enla_live_ab
                           gasbowelso      = ls_card-gas_bowel_so
                           gasbowelsoab    = ls_card-gas_bowel_so_ab
                           enmtears        = ls_card-enmt_ears
                           enmtearsab      = ls_card-enmt_ears_ab
                           enmtnose        = ls_card-enmt_nose
                           enmtnoseab      = ls_card-enmt_nose_ab
                           enmtmouth       = ls_card-enmt_mouth
                           enmtmouthab     = ls_card-enmt_mouth_ab
                           enmtlips        = ls_card-enmt_lips
                           enmtlipsab      = ls_card-enmt_lips_ab
                           enmthear        = ls_card-enmt_hear
                           enmthearab      = ls_card-enmt_hear_ab
                           cardpulse       = ls_card-card_pulse
                           cardpulseab     = ls_card-card_pulse_ab
                           cardcvs         = ls_card-card_cvs
                           cardcvsab       = ls_card-card_cvs_ab
                           cardoedema      = ls_card-card_oedema
                           cardoedemaab    = ls_card-card_oedema_ab
                           cardclubb       = ls_card-card_clubb
                           cardclubbab     = ls_card-card_clubb_ab
                           skinrash        = ls_card-skin_rash
                           skinrashab      = ls_card-skin_rash_ab
                           skinpalpat      = ls_card-skin_palpat
                           skinpalpatab    = ls_card-skin_palpat_ab
                           respeffort      = ls_card-resp_effort
                           respeffortab    = ls_card-resp_effort_ab
                           respauscul      = ls_card-resp_auscul
                           respausculab    = ls_card-resp_auscul_ab
                           resppercus      = ls_card-resp_percus
                           resppercusab    = ls_card-resp_percus_ab
                           otherfind       = ls_card-other_find
                           diagnosis       = ls_card-diagnosis
                           treatinves      = ls_card-treat_inves
                           treatmain       = ls_card-treat_main
                           hosrequir       = ls_card-hos_requir
                           hosstay         = ls_card-hos_stay
                           ztime           = ls_card-ztime
                           followdate      = ls_card-followdate

                       %control  = VALUE #(

                            chiefcomp         = if_abap_behv=>mk-on
                            histprstill       = if_abap_behv=>mk-on
                            allergy           = if_abap_behv=>mk-on
                            painscrn          = if_abap_behv=>mk-on
                            painscore         = if_abap_behv=>mk-on
                            painmanage        = if_abap_behv=>mk-on
                            pastmedhist       = if_abap_behv=>mk-on
                            familyhist        = if_abap_behv=>mk-on
                            socialhist        = if_abap_behv=>mk-on
                            currmedi          = if_abap_behv=>mk-on
*                            PhyHr             = if_abap_behv=>mk-on
*                            PhyBp             = if_abap_behv=>mk-on
*                            PhyResp           = if_abap_behv=>mk-on
*                            PhySpo2           = if_abap_behv=>mk-on
*                            PhyHeight         = if_abap_behv=>mk-on
*                            PhyWeight         = if_abap_behv=>mk-on
*                            PhyTemp           = if_abap_behv=>mk-on
                            nutrition         = if_abap_behv=>mk-on
                            remarks           = if_abap_behv=>mk-on
                            appsick           = if_abap_behv=>mk-on
                            appsickab         = if_abap_behv=>mk-on
                            appdys            = if_abap_behv=>mk-on
                            appdysab          = if_abap_behv=>mk-on
                            apphyd            = if_abap_behv=>mk-on
                            apphydab          = if_abap_behv=>mk-on
                            apppallor         = if_abap_behv=>mk-on
                            apppallorab       = if_abap_behv=>mk-on
                            appnutrist        = if_abap_behv=>mk-on
                            appnutristab      = if_abap_behv=>mk-on
                            gasabdo           = if_abap_behv=>mk-on
                            gasabdoab         = if_abap_behv=>mk-on
                            gashernias        = if_abap_behv=>mk-on
                            gasherniasab      = if_abap_behv=>mk-on
                            gasenlalive       = if_abap_behv=>mk-on
                            gasenlaliveab     = if_abap_behv=>mk-on
                            gasbowelso        = if_abap_behv=>mk-on
                            gasbowelsoab      = if_abap_behv=>mk-on
                            enmtears          = if_abap_behv=>mk-on
                            enmtearsab        = if_abap_behv=>mk-on
                            enmtnose          = if_abap_behv=>mk-on
                            enmtnoseab        = if_abap_behv=>mk-on
                            enmtmouth         = if_abap_behv=>mk-on
                            enmtmouthab       = if_abap_behv=>mk-on
                            enmtlips          = if_abap_behv=>mk-on
                            enmtlipsab        = if_abap_behv=>mk-on
                            enmthear          = if_abap_behv=>mk-on
                            enmthearab        = if_abap_behv=>mk-on
                            cardpulse         = if_abap_behv=>mk-on
                            cardpulseab       = if_abap_behv=>mk-on
                            cardcvs           = if_abap_behv=>mk-on
                            cardcvsab         = if_abap_behv=>mk-on
                            cardoedema        = if_abap_behv=>mk-on
                            cardoedemaab      = if_abap_behv=>mk-on
                            cardclubb         = if_abap_behv=>mk-on
                            cardclubbab       = if_abap_behv=>mk-on
                            skinrash          = if_abap_behv=>mk-on
                            skinrashab        = if_abap_behv=>mk-on
                            skinpalpat        = if_abap_behv=>mk-on
                            skinpalpatab      = if_abap_behv=>mk-on
                            respeffort        = if_abap_behv=>mk-on
                            respeffortab      = if_abap_behv=>mk-on
                            respauscul        = if_abap_behv=>mk-on
                            respausculab      = if_abap_behv=>mk-on
                            resppercus        = if_abap_behv=>mk-on
                            resppercusab      = if_abap_behv=>mk-on
                            otherfind         = if_abap_behv=>mk-on
                            diagnosis         = if_abap_behv=>mk-on
                            treatinves        = if_abap_behv=>mk-on
                            treatmain         = if_abap_behv=>mk-on
                            hosrequir         = if_abap_behv=>mk-on
                            hosstay           = if_abap_behv=>mk-on
                            ztime             = if_abap_behv=>mk-on
                            followdate        = if_abap_behv=>mk-on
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

        MODIFY ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
          ENTITY zhimsiprescpaedia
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
*****************************Created by Ravi Date : 7/Nov/25***Modified 20/Nov/25**************************

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_paedia.
    DATA reported_patient LIKE LINE OF reported-zhimsiprescpaedia.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_paedia IN LOCAL MODE
    ENTITY zhimsiprescpaedia
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_paedia
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid    ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhimsiprescpaedia.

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

          APPEND reported_patient  TO reported-zhimsiprescpaedia.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
