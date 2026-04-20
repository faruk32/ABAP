CLASS lhc_Surgicalsafetylist DEFINITION
  INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations
      FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations
      FOR SurgicalCheckList RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR SurgicalCheckList RESULT result.

    METHODS get_global_authorizations
      FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations
      FOR SurgicalCheckList RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys   FOR ACTION SurgicalCheckList~print_form
      RESULT    result.

    METHODS sysdate
      FOR DETERMINE ON MODIFY
      IMPORTING keys FOR SurgicalCheckList~sysdate.

    METHODS set_predefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR SurgicalCheckList~set_predefined_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_Surgicalsafetylist IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD sysdate.

    READ ENTITIES OF zsurg_i_checklist IN LOCAL MODE
    ENTITY  SurgicalCheckList
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_incident).

    LOOP AT lt_incident INTO DATA(ls_incident).

      TRY.
          DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.

      GET TIME STAMP FIELD DATA(systime).

      CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).

      MODIFY ENTITY IN LOCAL MODE zsurg_i_checklist
      UPDATE
      FIELDS ( zdate ztime )
      WITH VALUE #( ( %key      = ls_incident-%key
                      %is_draft = ls_incident-%is_draft
                      zdate     = systime_date
                      ztime     = systime_local
                      %control  = VALUE #( zdate = if_abap_behv=>mk-on
                                           ztime = if_abap_behv=>mk-on ) ) ) .

      CLEAR ls_incident.

    ENDLOOP.
    FREE lt_incident.

  ENDMETHOD.

  METHOD set_predefined_data.

    READ ENTITIES OF zsurg_i_checklist IN LOCAL MODE
      ENTITY SurgicalCheckList
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_surgical_checklist).

    IF lt_surgical_checklist IS NOT INITIAL.

      SELECT
        FROM zipd_adm
      FIELDS adm_id,
             patient_id,
             full_name,
             zage,
             zgender,
             adm_date,
             adm_under,
             uhid
     FOR ALL ENTRIES IN @lt_surgical_checklist
       WHERE patient_id = @lt_surgical_checklist-zpatient_id
        INTO TABLE @DATA(lt_surgical).

    ENDIF.

    LOOP AT lt_surgical_checklist INTO DATA(ls_surgical_checklist).

      DATA(ls_surgical) = VALUE #( lt_surgical[ patient_id = ls_surgical_checklist-zpatient_id ] OPTIONAL ).

      IF ls_surgical IS NOT INITIAL.

        MODIFY ENTITIES OF zsurg_i_checklist IN LOCAL MODE
        ENTITY SurgicalCheckList
        UPDATE
        FIELDS ( zpatient_id
                 name
                 zage
                 Zgender
                 nconsultant
                 uhid_no
                 inp_no )
        WITH VALUE #( ( %key        = ls_surgical_checklist-%key
                        %is_draft   = ls_surgical_checklist-%is_draft
                        zpatient_id = ls_surgical-patient_id
                        name        = ls_surgical-full_name
                        zage        = ls_surgical-zage
                        Zgender     = ls_surgical-zgender
                        nconsultant = ls_surgical-adm_under
                        uhid_no     = ls_surgical-uhid
                        inp_no      = ls_surgical-adm_id
                        %control = VALUE #( zpatient_id  = if_abap_behv=>mk-on
                                            name         = if_abap_behv=>mk-on
                                            zage         = if_abap_behv=>mk-on
                                            Zgender      = if_abap_behv=>mk-on
                                            nconsultant  = if_abap_behv=>mk-on
                                            uhid_no      = if_abap_behv=>mk-on
                                            inp_no       = if_abap_behv=>mk-on ) ) ) .

        CLEAR ls_surgical.

      ENDIF.

      CLEAR ls_surgical_checklist.

    ENDLOOP.

    FREE:
      lt_surgical_checklist,
      lt_surgical.

  ENDMETHOD.

  METHOD __json2abap.

    DATA(lo_input_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct) = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).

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

  METHOD print_form.

    TYPES:
      BEGIN OF lty_xml,
        pname                        TYPE zpatient_name,
        age                          TYPE zage,
        sex                          TYPE zgender,
        uhid_no                      TYPE c LENGTH 20,
        inp_no                       TYPE c LENGTH 20,    " Doubt about field name / which field value needs to pass
        nconsultant                  TYPE c LENGTH 30,
        nprocedure                   TYPE c LENGTH 100,
        zdate                        TYPE zdate,
        ztime                        TYPE ztime,
        anesthesis_time              TYPE ztime,
        skin_time                    TYPE ztime,
        ot_time                      TYPE ztime,
        identity_y                   TYPE c LENGTH 1,
        identity_n                   TYPE c LENGTH 1,
        site_y                       TYPE c LENGTH 1,
        site_n                       TYPE c LENGTH 1,
        procedure_y                  TYPE c LENGTH 1,
        procedure_n                  TYPE c LENGTH 1,
        consent_y                    TYPE c LENGTH 1,
        consent_n                    TYPE c LENGTH 1,
        site_marked_y                TYPE c LENGTH 1,
        site_marked_n                TYPE c LENGTH 1,
        site_marked_na               TYPE c LENGTH 1,
        ans_safety_chk_completed_y   TYPE c LENGTH 1,
        ans_safety_chk_completed_n   TYPE c LENGTH 1,
        pulse_oxi_on_patient_func_y  TYPE c LENGTH 1,
        pulse_oxi_on_patient_func_n  TYPE c LENGTH 1,
        known_allergy_y              TYPE c LENGTH 1,
        known_allergy_n              TYPE c LENGTH 1,
        yes_equip_assist_available_y TYPE c LENGTH 1,
        yes_equip_assist_available_n TYPE c LENGTH 1,
        access_fluids_planned_y      TYPE c LENGTH 1,
        access_fluids_planned_n      TYPE c LENGTH 1,
        access_fluids_planned_na     TYPE c LENGTH 1,
        blood_unit_resv_y            TYPE c LENGTH 1,
        blood_unit_resv_n            TYPE c LENGTH 1,
        blood_unit_resv_na           TYPE c LENGTH 1,
        avail_implant_y              TYPE c LENGTH 1,
        avail_implant_n              TYPE c LENGTH 1,
        avail_implant_na             TYPE c LENGTH 1,
        avail_implant_yes_value      TYPE c LENGTH 1,   " Which field value needs to pass and what is the data type length
        spcl_med_eqp_y               TYPE c LENGTH 1,
        spcl_med_eqp_n               TYPE c LENGTH 1,
        spcl_med_eqp_na              TYPE c LENGTH 1,
        spcl_med_equip_yes_value     TYPE c LENGTH 1,   " Which field value needs to pass and what is the data type length
        avl_relavant_doc_y           TYPE c LENGTH 1,
        avl_relavant_doc_n           TYPE c LENGTH 1,
        anesthesia_sign_nurse        TYPE c LENGTH 30,
        anesthesia_sign_anesthesist  TYPE c LENGTH 30,
        name_and_role_y              TYPE c LENGTH 1,
        name_and_role_n              TYPE c LENGTH 1,
        correct_patient_y            TYPE c LENGTH 1,
        correct_patient_n            TYPE c LENGTH 1,
        correct_site_y               TYPE c LENGTH 1,
        correct_site_n               TYPE c LENGTH 1,
        correct_procedure_y          TYPE c LENGTH 1,
        correct_procedure_n          TYPE c LENGTH 1,
        antibiotic_y                 TYPE c LENGTH 1,
        antibiotic_n                 TYPE c LENGTH 1,
        antibiotic_na                TYPE c LENGTH 1,
        antibiotic_name              TYPE c LENGTH 30,
        antcp_blood_loss_y           TYPE c LENGTH 1,
        antcp_blood_loss_n           TYPE c LENGTH 1,
        antcp_blood_loss_na          TYPE c LENGTH 1,
        patient_specific_cncrn_y     TYPE c LENGTH 1,
        patient_specific_cncrn_n     TYPE c LENGTH 1,
        patient_specific_cncrn_na    TYPE c LENGTH 1,
        been_cnfrmd_y                TYPE c LENGTH 1,
        been_cnfrmd_n                TYPE c LENGTH 1,
        been_cnfrmd_na               TYPE c LENGTH 1,
        issue_concern_y              TYPE c LENGTH 1,
        issue_concern_n              TYPE c LENGTH 1,
        issue_concern_na             TYPE c LENGTH 1,
        skin_sign_nurse              TYPE c LENGTH 30,
        skin_sign_anesthesist        TYPE c LENGTH 30,
        name_procedure_rcorded_y     TYPE c LENGTH 1,
        name_procedure_rcorded_n     TYPE c LENGTH 1,
        counts_y                     TYPE c LENGTH 1,
        counts_n                     TYPE c LENGTH 1,
        counts_na                    TYPE c LENGTH 1,
        specimen_y                   TYPE c LENGTH 1,
        specimen_n                   TYPE c LENGTH 1,
        specimen_na                  TYPE c LENGTH 1,
        problem_y                    TYPE c LENGTH 1,
        problem_n                    TYPE c LENGTH 1,
        problem_na                   TYPE c LENGTH 1,
        key_consern_recovery_y       TYPE c LENGTH 1,
        key_consern_recovery_n       TYPE c LENGTH 1,
        ot_sign_nurse                TYPE c LENGTH 30,
        ot_sign_anesthesist          TYPE c LENGTH 30,
        ot_sign_surgeon              TYPE c LENGTH 30,
      END OF lty_xml,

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

    DATA:
      lt_xml             TYPE STANDARD TABLE OF lty_xml,
      ls_xml             TYPE lty_xml,

      rs_form            TYPE ty_form_body,
      rs_template        TYPE ty_template_body,
      http_header_fields TYPE if_web_http_request=>name_value_pairs,
      lv_date_time       TYPE zde_char50.

    " Get user local time zone
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    " Get surgical safety checklist
    READ ENTITIES OF zsurg_i_checklist IN LOCAL MODE
    ENTITY SurgicalCheckList
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_surg_check_list).

    LOOP AT lt_surg_check_list ASSIGNING FIELD-SYMBOL(<fs_surg_check_list>).

      ls_xml-pname           = <fs_surg_check_list>-name.
      ls_xml-age             = <fs_surg_check_list>-zage.
      ls_xml-sex             = <fs_surg_check_list>-zgender.
      ls_xml-uhid_no         = <fs_surg_check_list>-uhid_no.
      ls_xml-inp_no          = <fs_surg_check_list>-inp_no.
      ls_xml-nconsultant     = <fs_surg_check_list>-nconsultant.
      ls_xml-nprocedure      = <fs_surg_check_list>-nprocedure.
      ls_xml-zdate           = <fs_surg_check_list>-zdate.
      ls_xml-ztime           = <fs_surg_check_list>-ztime.
      ls_xml-anesthesis_time = <fs_surg_check_list>-sintime.
      ls_xml-skin_time       = <fs_surg_check_list>-touttime.
      ls_xml-ot_time         = <fs_surg_check_list>-souttime.

      " 13 - Identity
      IF <fs_surg_check_list>-identity_ok = 'YES'.
        ls_xml-identity_y = 1.
      ELSE.
        ls_xml-identity_n = 1.
      ENDIF.

      " 14 - Site
      IF <fs_surg_check_list>-site_ok = 'YES'.
        ls_xml-site_y = 1.
      ELSE.
        ls_xml-site_n = 1.
      ENDIF.

      " 15 - Procedure
      IF <fs_surg_check_list>-procedure_ok = 'YES'.
        ls_xml-procedure_y = 1.
      ELSE.
        ls_xml-procedure_n = 1.
      ENDIF.

      " 16 - Consent
      IF <fs_surg_check_list>-consent_ok = 'YES'.
        ls_xml-consent_y = 1.
      ELSE.
        ls_xml-consent_n = 1.
      ENDIF.

      " 17 - Site Marked
      IF <fs_surg_check_list>-site_marked = 'YES'.
        ls_xml-site_marked_y = 1.
      ELSEIF <fs_surg_check_list>-site_marked = 'NO'.
        ls_xml-site_marked_n = 1.
      ELSE.
        ls_xml-site_marked_na = 1.
      ENDIF.

      " 18 - Anesthesia Safety Check Completed
      IF <fs_surg_check_list>-anesthesia_check = 'YES'.
        ls_xml-ans_safety_chk_completed_y = 1.
      ELSE.
        ls_xml-ans_safety_chk_completed_n = 1.
      ENDIF.

      " 19 - Pulse Oximeter
      IF <fs_surg_check_list>-pulse_oximeter = 'YES'.
        ls_xml-pulse_oxi_on_patient_func_y = 1.
      ELSE.
        ls_xml-pulse_oxi_on_patient_func_n = 1.
      ENDIF.

      " 20 - Known allergy
      IF <fs_surg_check_list>-allergy = 'YES'.
        ls_xml-known_allergy_y = 1.
      ELSE.
        ls_xml-known_allergy_n = 1.
      ENDIF.

      " 21 - Difficult Airway
      IF <fs_surg_check_list>-difficult_airway = 'YES'.
        ls_xml-yes_equip_assist_available_y = 1.
      ELSE.
        ls_xml-yes_equip_assist_available_n = 1.
      ENDIF.

      " 22 - Intravenous Access Planned
      IF <fs_surg_check_list>-iv_access_planned = 'YES'.
        ls_xml-access_fluids_planned_y = 1.
      ELSEIF <fs_surg_check_list>-iv_access_planned = 'NO'.
        ls_xml-access_fluids_planned_n = 1.
      ELSE.
        ls_xml-access_fluids_planned_na = 1.
      ENDIF.

      " 23 - Blood Reserved
      IF <fs_surg_check_list>-blood_reserved = 'YES'.
        ls_xml-BLOOD_UNIT_RESV_y = 1.
      ELSEIF <fs_surg_check_list>-blood_reserved = 'NO'.
        ls_xml-BLOOD_UNIT_RESV_n = 1.
      ELSE.
        ls_xml-BLOOD_UNIT_RESV_na = 1.
      ENDIF.

      " 24 - Implant Available
      IF <fs_surg_check_list>-implant_available = 'YES'.
        ls_xml-avail_implant_y = 1.
      ELSEIF <fs_surg_check_list>-implant_available = 'NO'.
        ls_xml-avail_implant_n = 1.
      ELSE.
        ls_xml-avail_implant_na = 1.
      ENDIF.

      " 25 - Availability of Implant
*      ls_xml-avail_implant_yes_value   = <fs_surg_check_list>- .   " Which field needs to pass

      " 26 - Special Equipment
      IF <fs_surg_check_list>-special_equipment = 'YES'.
        ls_xml-spcl_med_eqp_y = 1.
      ELSEIF <fs_surg_check_list>-special_equipment = 'NO'.
        ls_xml-spcl_med_eqp_n = 1.
      ELSE.
        ls_xml-spcl_med_eqp_na = 1.
      ENDIF.

      " 27 -
*      ls_xml-spcl_med_equip_yes_value   = <fs_surg_check_list>- .  " Which field needs to pass

      " 28 - Imaging Available
      IF <fs_surg_check_list>-imaging_available = 'YES'.
        ls_xml-avl_relavant_doc_y = 1.
      ELSE.
        ls_xml-avl_relavant_doc_n = 1.
      ENDIF.

      " 29 - Nurse Signature
      ls_xml-anesthesia_sign_nurse = <fs_surg_check_list>-nurse_signature.

      " 30 - Anesthetist Signature
      ls_xml-anesthesia_sign_anesthesist = <fs_surg_check_list>-anesthetist_signature.

      " 31 - Team Introduced
      IF <fs_surg_check_list>-team_introduced = 'YES'.
        ls_xml-name_and_role_y = 1.
      ELSE.
        ls_xml-name_and_role_n = 1.
      ENDIF.

      " 32 - Correct Patient
      IF <fs_surg_check_list>-correct_patient = 'YES'.
        ls_xml-correct_patient_y = 1.
      ELSE.
        ls_xml-correct_patient_n = 1.
      ENDIF.

      " 33 - Correct Site
      IF <fs_surg_check_list>-correct_site = 'YES'.
        ls_xml-correct_site_y = 1.
      ELSE.
        ls_xml-correct_site_n = 1.
      ENDIF.

      " 34 - Correct Procedure
      IF <fs_surg_check_list>-correct_procedure = 'YES'.
        ls_xml-correct_procedure_y = 1.
      ELSE.
        ls_xml-correct_procedure_n = 1.
      ENDIF.

      " 35 - Antibiotic Given
      IF <fs_surg_check_list>-antibiotic_given = 'YES'.
        ls_xml-antibiotic_y = 1.
      ELSEIF <fs_surg_check_list>-antibiotic_given = 'NO'.
        ls_xml-antibiotic_n = 1.
      ELSE.
        ls_xml-antibiotic_na = 1.
      ENDIF.

      " 36 - Antibiotic Name
      ls_xml-antibiotic_name = <fs_surg_check_list>-antibiotic_name.

      " 37 - Surgeon Review
      IF <fs_surg_check_list>-surgeon_review = 'YES'.
        ls_xml-antcp_blood_loss_y = 1.
      ELSEIF <fs_surg_check_list>-surgeon_review = 'NO'.
        ls_xml-antcp_blood_loss_n = 1.
      ELSE.
        ls_xml-antcp_blood_loss_na = 1.
      ENDIF.

      " 38 - Anesthesia Review
      IF <fs_surg_check_list>-anthesia_review = 'YES'.
        ls_xml-patient_specific_cncrn_y = 1.
      ELSEIF <fs_surg_check_list>-anthesia_review = 'NO'.
        ls_xml-patient_specific_cncrn_n = 1.
      ELSE.
        ls_xml-patient_specific_cncrn_na = 1.
      ENDIF.

      " 39 - Has Sterility
      IF <fs_surg_check_list>-has_sterlity = 'YES'.
        ls_xml-been_cnfrmd_y = 1.
      ELSEIF <fs_surg_check_list>-has_sterlity = 'NO'.
        ls_xml-been_cnfrmd_n = 1.
      ELSE.
        ls_xml-been_cnfrmd_na = 1.
      ENDIF.

      " 40 - Issue Concerned
      IF <fs_surg_check_list>-issue_concenrn = 'YES'.
        ls_xml-issue_concern_y = 1.
      ELSEIF <fs_surg_check_list>-issue_concenrn = 'NO'.
        ls_xml-issue_concern_n = 1.
      ELSE.
        ls_xml-issue_concern_na = 1.
      ENDIF.

      " 41 - Skin Nurse Signature
      ls_xml-skin_sign_nurse = <fs_surg_check_list>-nurse_signature_t.

      " 42 - Skin Anesthesist Signature
      ls_xml-skin_sign_anesthesist = <fs_surg_check_list>-anesthetist_signature_t.

      " 43 - Procedure Recorded
      IF <fs_surg_check_list>-procedure_recorded = 'YES'.
        ls_xml-name_procedure_rcorded_y = 1.
      ELSE.
        ls_xml-name_procedure_rcorded_n = 1.
      ENDIF.

      " 44 - Instrument Count
      IF <fs_surg_check_list>-instrument_count_ok = 'YES'.
        ls_xml-counts_y = 1.
      ELSEIF <fs_surg_check_list>-instrument_count_ok = 'NO'.
        ls_xml-counts_n = 1.
      ELSE.
        ls_xml-counts_na = 1.
      ENDIF.

      " 45 - Specimen Labelled
      IF <fs_surg_check_list>-specimen_labelled = 'YES'.
        ls_xml-specimen_y = 1.
      ELSEIF <fs_surg_check_list>-specimen_labelled = 'NO'.
        ls_xml-specimen_n = 1.
      ELSE.
        ls_xml-specimen_na = 1.
      ENDIF.

      " 46 - Equipment Problems
      IF <fs_surg_check_list>-equipment_problems = 'YES'.
        ls_xml-problem_y = 1.
      ELSEIF <fs_surg_check_list>-equipment_problems = 'NO'.
        ls_xml-problem_n = 1.
      ELSE.
        ls_xml-problem_na = 1.
      ENDIF.

      " 47 - Recovery Concerns
      IF <fs_surg_check_list>-recovery_concerns = 'YES'.
        ls_xml-key_consern_recovery_y = 1.
      ELSE.
        ls_xml-key_consern_recovery_n = 1.
      ENDIF.

      " 48 - OT Nurse Signature
      ls_xml-ot_sign_nurse = <fs_surg_check_list>-nurse_signature_s.

      " 49 - OT Anesthesist Signature
      ls_xml-ot_sign_anesthesist = <fs_surg_check_list>-anesthetist_signature_s.

      " 50 - OT Surgeon Signature
      ls_xml-ot_sign_surgeon = <fs_surg_check_list>-surgeon_signature_s.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zsurgical SOURCE root = ls_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output( ).

      TRY.
          " Create https destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_pres) = cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
          DATA(lo_web_http_client_pres)  = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

          " Adding headers
          DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
          lo_web_http_request_pres->set_header_fields( VALUE #( (  name = 'Authorization' value = 'basic' )
                                                                (  name = 'Accept'        value = 'application/json' )
                                                                (  name = 'token_type'    value = 'bearer' ) ) ).

          " Get CSRF token
          lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
                                                                                 i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          DATA(http_response_pres)      = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_pres)   = http_response_pres->get_status( ).
          DATA(x_csrf_token_pres)       = http_response_pres->get_header_field( 'x-csrf-token' ).
          DATA(cookies_pres)            = http_response_pres->get_cookies(  ).
          DATA(http_response_body_pres) = http_response_pres->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                        ( name = 'x-csrf-token' value =  x_csrf_token_pres ) ).

          LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
            lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name    = <fs_cookies_pres>-name
                                                                       i_path    = <fs_cookies_pres>-path
                                                                       i_value   = <fs_cookies_pres>-value
                                                                       i_domain  = <fs_cookies_pres>-domain
                                                                       i_expires = <fs_cookies_pres>-expires
                                                                       i_secure  = <fs_cookies_pres>-secure ).
          ENDLOOP.

          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          " Set request method and execute request
          DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
          DATA(bearer_pres)               = lo_web_http_response_pres->get_header_field( 'access_token' ).
          DATA(lv_response_pres)          = lo_web_http_response_pres->get_text( ).
          DATA(lv_header_ipd)             = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "Error handling
      ENDTRY.

      SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

      LOOP AT itab_pres INTO DATA(ls_tab_pres).

        IF sy-tabix EQ 1.

          SHIFT ls_tab_pres BY 17 PLACES LEFT.
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.

      TRY.
          " Create HTTPS destination by URL; API end point for API sand box
          DATA(lo_http_destination2_pres) = cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_SURG_CHECKLIST' ).

          " Create HTTP client by destination
          DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

          " Adding headers
          DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
          lo_web_http_request2_pres->set_header_fields( VALUE #( (  name = if_web_http_header=>authorization value = bearer_token_pres )
                                                                 (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
                                                                 (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
                                                                 (  name = 'DataServiceVersion' value = '2.0' )
                                                                 (  name = if_web_http_header=>accept value = 'application/json' ) ) ).

          " Set request method and execute request
          DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
          DATA(lv_response2_pres)          = lo_web_http_response2_pres->get_text( ).


          DATA lr_data_pres TYPE REF TO data.
          lr_data_pres = /ui2/cl_json=>generate( json        = lv_response2_pres
                                                 pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).

          IF lr_data_pres IS BOUND.

            ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).

            __json2abap( EXPORTING
                           ir_input_data = <data3>
                         CHANGING
                           cr_abap_data  = rs_form ).

          ENDIF.

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          " Error handling
      ENDTRY.

      TRY.

          " Create HTTP destination by URL; API end point for API sand box
          DATA(lo_http_destination3_pres) = cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_SURG_CHECKLIST/templates/ZYEMR_SURG_CHECKLIST' ).

          " Create HTTP client by destination
          DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

          " Adding headers
          DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
          lo_web_http_request3_pres->set_header_fields( VALUE #( (  name  = 'Authorization'
                                                                    value = bearer_token_pres )
                                                                 (  name  = 'TPUSER'
                                                                    value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
                                                                 (  name  = 'TPPASSWORD'
                                                                    value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
                                                                 (  name  = 'DataServiceVersion'
                                                                    value = '2.0' )
                                                                 (  name  = 'Accept'
                                                                    value = 'application/json' )
                                                                 (  name  = 'Content-Type'
                                                                    value = 'application/json' ) ) ).

          TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  cx_web_message_error INTO DATA(lx_msg_error_pres).

          ENDTRY.

          " Set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.

          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          " Error handling
      ENDTRY.

      DATA lr_data4 TYPE REF TO data.

      lr_data4 = /ui2/cl_json=>generate( json        = lv_response3_pres
                                         pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).

      IF lr_data4 IS BOUND.

        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).

        __json2abap( EXPORTING
                       ir_input_data = <data4>
                     CHANGING
                       cr_abap_data  = rs_template ).

      ENDIF.

      TRY.

          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf) ).

        CATCH cx_fp_ads_util.
          " Handle exception
      ENDTRY.

      <fs_surg_check_list>-attachment = lv_pdf.
      <fs_surg_check_list>-mimetype   = 'APPLICATION/PDF'.

      CONCATENATE 'Surgical Checklist' <fs_surg_check_list>-zpatient_id  '.PDF' INTO <fs_surg_check_list>-filename.

      MODIFY ENTITIES OF zsurg_i_checklist IN LOCAL MODE
      ENTITY SurgicalCheckList
      UPDATE
      FIELDS ( attachment
               mimetype
               filename )
      WITH CORRESPONDING #( lt_surg_check_list )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

      " Read changed data for action result
      READ ENTITIES OF zsurg_i_checklist IN LOCAL MODE
      ENTITY SurgicalCheckList
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
                          ( %tky   = diss-%tky
                            %param = diss ) ).

    ENDLOOP.

    UNASSIGN <fs_surg_check_list>.

    FREE lt_surg_check_list.

  ENDMETHOD.

  METHOD get_instance_features.

  ENDMETHOD.

ENDCLASS.
