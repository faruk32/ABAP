CLASS lhc_initialassessment DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR initialassessment RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR initialassessment RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR initialassessment RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION initialassessment~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR initialassessment~setpredefined_data.

    METHODS validatemandatory FOR VALIDATE ON SAVE
      IMPORTING keys FOR initialassessment~validatemandatory.
    METHODS setonsave FOR DETERMINE ON SAVE
      IMPORTING keys FOR initialassessment~setonsave.
    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE initialassessment.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_initialassessment IMPLEMENTATION.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'INIT_ASSES'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
     ENTITY initialassessment
     ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_person).

    SELECT adm_id, zgender FROM zipd_adm FOR ALL ENTRIES IN @lt_person
    WHERE adm_id = @lt_person-patientcode INTO TABLE @DATA(lt_genders).

    LOOP AT lt_person ASSIGNING FIELD-SYMBOL(<ls_person>).

      SELECT SINGLE * FROM zinit_assess_v2
      WHERE zuuid = @<ls_person>-zuuid
      AND patient_code = @<ls_person>-patientcode
      INTO @DATA(ls_validate).

      DATA(lv_mandatory) = xsdbool( lt_genders[ adm_id = <ls_person>-patientcode ]-zgender = 'FEMALE' ).

      APPEND VALUE #(
   %tky = <ls_person>-%tky

   %field-entrydate    = COND #( WHEN ls_validate IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )

   %field-entrytime    = COND #( WHEN ls_validate IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )

   %field-Date1    = COND #( WHEN ls_validate IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )

   %field-Date2   = COND #( WHEN ls_validate IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )

   %field-time1    = COND #( WHEN ls_validate IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )

   %field-time2   = COND #( WHEN ls_validate IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <ls_person>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   ) TO result.

      IF lv_mandatory = abap_true.
        result[ 1 ]-%field-gynecologyhistory = if_abap_behv=>fc-f-mandatory.
      ENDIF.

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
    WHERE appname = 'INIT_ASSES'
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

  METHOD print_form.


    TYPES: BEGIN OF st_xml,
             pname              TYPE zinit_assess-patient_name,
             age                TYPE zinit_assess-age,
             sex                TYPE zinit_assess-sex,
             uhid               TYPE zinit_assess-patient_code,
             inpno              TYPE zinit_assess-patient_code,
             patname            TYPE zinit_assess-patient_name,
             adm_date           TYPE zinit_assess-adm_date,
             consultant         TYPE zinit_assess-consultant_name,
             chief_complaint    TYPE zinit_assess-chief_complaints,
             history_present    TYPE zinit_assess-hist_present_illness,
             history_past       TYPE zinit_assess-hist_past_illness_opt,
             history_past_desc  TYPE zinit_assess-hist_past_illness,
             family_history     TYPE zinit_assess-family_history,
             personal_history   TYPE zinit_assess-personal_history,
             obstetrics         TYPE zinit_i_assessment-gynecologyhistory,
             medication_history TYPE zinit_assess-medication_history,
             allergy            TYPE zinit_assess-allergy,
             pain               TYPE zinit_assess-pain_assessment,
             pulse              TYPE zinit_assess-pulse_rate,
             temp               TYPE zinit_assess-temperature,
             resprate           TYPE zinit_assess-respiratory_rate,
             bp                 TYPE zinit_assess-blood_pressure,
             other_finding      TYPE zinit_assess-other_relevant_finding,
             spo2               TYPE zinit_assess-spo2,
             cbc                TYPE zinit_assess-cbc,
             gcs                TYPE zinit_assess-gcs,
             cardio             TYPE zinit_assess-cardiovascular_system,
             respiratory        TYPE zinit_assess-respiratory_system,
             abdomen            TYPE zinit_assess-abdomen,
             cns                TYPE zinit_assess-cns,
             genito             TYPE zinit_assess-genitourinarysystem,
             muscle             TYPE zinit_assess-musculoskeletalsystem,
             other_systemic     TYPE zinit_assess-other_systemic_exam,
             prov_diagnosis     TYPE zinit_assess-provisional_diagnosis,
             investigations     TYPE zinit_assess-investigation_advised,
             interventions      TYPE zinit_assess-medication_advised,
             diet_plan          TYPE zinit_assess-diet_plan,
             further_plan       TYPE zinit_assess-further_plan,
             rehab              TYPE zinit_assess-rehabilitation_plan,
             outcome            TYPE zinit_assess-outcome_expectation,
             mo_sign            TYPE zinit_assess-sign_mo,
             mo_name            TYPE zinit_assess-name_mo,
             mo_reg             TYPE zinit_assess-registration_number,
             rel_sign           TYPE zinit_assess-sign_patient,
             rel_name           TYPE zinit_assess-name_patient,
             cons_sign          TYPE zinit_assess-sign_consultant,
             cons_name          TYPE zinit_assess-name_consultant,
             cons_reg           TYPE zinit_assess-reg_number_consultant,
             cons_date_time     TYPE string,
             sysdate            TYPE zinit_assess-entry_date,
             systime            TYPE zinit_assess-entry_time,
             date1              TYPE zinit_assess-entry_date,
             date2              TYPE zinit_assess-entry_date,
             time1              TYPE zinit_assess-entry_time,
             time2              TYPE zinit_assess-entry_time,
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

    DATA: lt_xml TYPE STANDARD TABLE OF st_xml,
          wa_xml TYPE st_xml.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.


    READ ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
    ENTITY initialassessment ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>) .

      wa_xml-pname = <fs_patient>-patientname .
      wa_xml-patname = <fs_patient>-patientname .
      wa_xml-age = <fs_patient>-age .
      wa_xml-sex = <fs_patient>-sex .
      wa_xml-uhid = <fs_patient>-patientid .
      wa_xml-inpno = <fs_patient>-patientcode .
      wa_xml-adm_date = <fs_patient>-admissiondate .
      wa_xml-consultant = <fs_patient>-consultantname .
      wa_xml-chief_complaint = <fs_patient>-chiefcomplaints .
      wa_xml-history_present = <fs_patient>-histpresentillness.
      wa_xml-history_past = <fs_patient>-histpastillnessopt .
      wa_xml-history_past_desc = <fs_patient>-histpastillness .
      wa_xml-family_history = <fs_patient>-familyhistory .
      wa_xml-personal_history = <fs_patient>-personalhistory .
      wa_xml-obstetrics = <fs_patient>-gynecologyhistory .
      wa_xml-medication_history = <fs_patient>-medicationhistory .
      wa_xml-allergy =  <fs_patient>-allergy .
      wa_xml-pain = <fs_patient>-painassessment .
      wa_xml-pulse = <fs_patient>-pulserate .
      wa_xml-temp = <fs_patient>-temperature .
      wa_xml-resprate = <fs_patient>-respiratoryrate .
      wa_xml-bp = <fs_patient>-bloodpressure .
      wa_xml-other_finding = <fs_patient>-otherrelevantfinding .
      wa_xml-spo2 = <fs_patient>-spo2 .
      wa_xml-cbc = <fs_patient>-cbc .
      wa_xml-gcs = <fs_patient>-gcs .
      wa_xml-cardio = <fs_patient>-cardiovascularsystem .
      wa_xml-respiratory = <fs_patient>-respiratorysystem .
      wa_xml-abdomen = <fs_patient>-abdomen .
      wa_xml-cns = <fs_patient>-cns  .
      wa_xml-genito = <fs_patient>-genitourinarysystem.
      wa_xml-muscle = <fs_patient>-musculoskeletalsystem .
      wa_xml-other_systemic = <fs_patient>-othersystemicexam .
      wa_xml-prov_diagnosis = <fs_patient>-provisionaldiagnosis .
      wa_xml-investigations = <fs_patient>-investigationadvised .
      wa_xml-interventions = <fs_patient>-medicationadvised .
      wa_xml-diet_plan = <fs_patient>-dietplan .
      wa_xml-further_plan = <fs_patient>-furtherplan.
      wa_xml-rehab = <fs_patient>-rehabilitationplan.
      wa_xml-outcome = <fs_patient>-outcomeexpectation .
      wa_xml-mo_sign = <fs_patient>-signmo .
      wa_xml-mo_name = <fs_patient>-namemo .
      wa_xml-mo_reg = <fs_patient>-registrationnumber .
      wa_xml-rel_sign = <fs_patient>-signpatient .
      wa_xml-rel_name = <fs_patient>-namepatient .
      wa_xml-cons_sign = <fs_patient>-signconsultant .
      wa_xml-cons_name = <fs_patient>-nameconsultant.
      wa_xml-cons_reg = <fs_patient>-regnumberconsultant .
      wa_xml-sysdate = <fs_patient>-entrydate .
      wa_xml-systime = <fs_patient>-entrytime .
      wa_xml-date1 = <fs_patient>-date1 .
      wa_xml-time1 = <fs_patient>-time1 .
      wa_xml-date2 = <fs_patient>-date2 .
      wa_xml-time2 = <fs_patient>-time2 .
      wa_xml-cons_date_time = |{ <fs_patient>-date3 DATE = USER } { <fs_patient>-time3 TIME = USER } |.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_phys_assess_v2 SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHYS_ASSESS_V2' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHYS_ASSESS_V2/templates/ZPHYS_ASSESS_V2' ).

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
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZPHYS_ASSESS_V2/ZPHYS_ASSESS_V2"}' ).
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

      CONCATENATE 'Physician Intial Assessment_' <fs_patient>-patientcode '_' <fs_patient>-patientname  '.PDF' INTO <fs_patient>-filename.

      MODIFY ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
      ENTITY initialassessment
      UPDATE FIELDS ( attachment filename mimetype  )
           WITH CORRESPONDING #( it_patient )
           REPORTED DATA(report_pdf)
           FAILED DATA(failed_pdf).


      READ ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
      ENTITY initialassessment
      ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(dis) .

      result = VALUE #( FOR diss IN dis
             ( %tky   = diss-%tky
               %param = diss ) ).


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

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).

    READ ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
    ENTITY initialassessment ALL FIELDS WITH
   CORRESPONDING #( keys ) RESULT DATA(it_assessment).

    LOOP AT it_assessment ASSIGNING FIELD-SYMBOL(<fs_assessment>).

      IF <fs_assessment>-patientcode IS NOT INITIAL.
        SELECT SINGLE patient_id, full_name, zage, zgender, adm_date, adm_under FROM zipd_adm WHERE adm_id = @<fs_assessment>-patientcode INTO @DATA(ls_assessment).


        MODIFY ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
        ENTITY initialassessment UPDATE FIELDS ( patientname age sex admissiondate entrydate entrytime
        datetime1 date1 time1 datetime2 date2 time2 consultantname prunit tempunit rrunit bpunit spunit cbcunit patientid )
        WITH VALUE #( ( %key = <fs_assessment>-%key
                        %is_draft = <fs_assessment>-%is_draft
                        patientname = ls_assessment-full_name
                        patientid = ls_assessment-patient_id
                        age = ls_assessment-zage
                        sex = ls_assessment-zgender
                        admissiondate = ls_assessment-adm_date
*                        entrydate = sysdate_local
                        entrytime = systime_local
*                        datetime1 = |{ sysdate_local DATE = USER } { systime_local TIME = USER }|
*                        datetime2 = |{ sysdate_local DATE = USER } { systime_local TIME = USER }|
                        prunit = '/minute'
                        tempunit = 'Fahrenheit'
                        rrunit = '/minute'
                        bpunit = 'mmHg'
                        spunit = '%'
                        cbcunit = 'mg/dl'
                        consultantname = ls_assessment-adm_under
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           admissiondate = if_abap_behv=>mk-on
                           entrydate = if_abap_behv=>mk-on
                           entrytime = if_abap_behv=>mk-on
                           datetime1 = if_abap_behv=>mk-on
                           date1     = if_abap_behv=>mk-on
                           time1     = if_abap_behv=>mk-on
                           datetime2 = if_abap_behv=>mk-on
                           date2     = if_abap_behv=>mk-on
                           time2     = if_abap_behv=>mk-on
                           prunit = if_abap_behv=>mk-on
                           tempunit = if_abap_behv=>mk-on
                           rrunit = if_abap_behv=>mk-on
                           bpunit = if_abap_behv=>mk-on
                           spunit = if_abap_behv=>mk-on
                           cbcunit = if_abap_behv=>mk-on
                           patientid = if_abap_behv=>mk-on
                           consultantname = if_abap_behv=>mk-on ) ) ) .

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validatemandatory.
    READ ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
    ENTITY initialassessment ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_person).

    LOOP AT lt_person ASSIGNING FIELD-SYMBOL(<ls_person>) .

      IF <ls_person>-sex = 'FEMALE' AND
        <ls_person>-gynecologyhistory IS INITIAL  .
        APPEND VALUE #(
               %key = <ls_person>-%key
               %msg = new_message_with_text(
           text = 'Please fill all the mandatory fields.'
           severity = if_abap_behv_message=>severity-error
         )
             ) TO reported-initialassessment .
        APPEND VALUE #(
              %key = <ls_person>-%key
           ) TO failed-initialassessment .

      ENDIF.

      IF   <ls_person>-chiefcomplaints IS INITIAL
        OR <ls_person>-histpresentillness IS INITIAL
        OR <ls_person>-histpastillness IS INITIAL
        OR <ls_person>-familyhistory IS INITIAL
        OR <ls_person>-medicationhistory IS INITIAL
        OR <ls_person>-allergy IS INITIAL
        OR <ls_person>-painassessment IS INITIAL
        OR <ls_person>-pulserate IS INITIAL
        OR <ls_person>-temperature IS INITIAL
        OR <ls_person>-respiratoryrate IS INITIAL
        OR <ls_person>-bloodpressure IS INITIAL
        OR <ls_person>-otherrelevantfinding IS INITIAL
        OR <ls_person>-spo2 IS INITIAL
        OR <ls_person>-cbc IS INITIAL
        OR <ls_person>-gcs IS INITIAL
        OR <ls_person>-cardiovascularsystem IS INITIAL
        OR <ls_person>-abdomen IS INITIAL
        OR <ls_person>-cns IS INITIAL
        OR <ls_person>-genitourinarysystem IS INITIAL
        OR <ls_person>-musculoskeletalsystem IS INITIAL
        OR <ls_person>-provisionaldiagnosis IS INITIAL
        OR <ls_person>-investigationadvised IS INITIAL
        OR <ls_person>-medicationadvised IS INITIAL
        OR <ls_person>-dietplan IS INITIAL
        OR <ls_person>-furtherplan IS INITIAL
        OR <ls_person>-outcomeexpectation IS INITIAL.
        APPEND VALUE #(
                 %key = <ls_person>-%key
                 %msg = new_message_with_text(
             text = 'Please fill all the mandatory fields.'
             severity = if_abap_behv_message=>severity-error
           )
               ) TO reported-initialassessment .
        APPEND VALUE #(
              %key = <ls_person>-%key
           ) TO failed-initialassessment .

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD setonsave.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sysdate_local) TIME DATA(systime_local).

    READ ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
    ENTITY initialassessment ALL FIELDS WITH
   CORRESPONDING #( keys ) RESULT DATA(it_assessment).

    LOOP AT it_assessment ASSIGNING FIELD-SYMBOL(<fs_assessment>) .
      IF <fs_assessment>-patientcode IS NOT INITIAL.
        MODIFY ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
        ENTITY initialassessment
        UPDATE FIELDS ( entrydate datetime1 date1 time1 datetime2 date2 time2 )
        WITH VALUE #( (  %key = <fs_assessment>-%key
                         %is_draft = <fs_assessment>-%is_draft
                         entrydate = sysdate_local
*                         entrytime = systime_local
                         datetime1 = |{ sysdate_local DATE = USER } { systime_local TIME = USER }|
                         date1     = sysdate_local
                         time1     = systime_local
                         datetime2 = |{ sysdate_local DATE = USER } { systime_local TIME = USER }|
                         date2     = sysdate_local
                         time2     = systime_local
                         %control = VALUE #( entrydate = if_abap_behv=>mk-on
*                                           entrytime = if_abap_behv=>mk-on
                                           datetime1 = if_abap_behv=>mk-on
                                           date1     = if_abap_behv=>mk-on
                                           time1     = if_abap_behv=>mk-on
                                           datetime2 = if_abap_behv=>mk-on
                                           date2     = if_abap_behv=>mk-on
                                           time2     = if_abap_behv=>mk-on

                                        )
                    ) ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD precheck_create.
*   READ ENTITIES OF zinit_i_assessment_v2 IN LOCAL MODE
*    ENTITY initialassessment ALL FIELDS WITH
*   CORRESPONDING #( keys ) RESULT DATA(it_assessment).

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<fs_assessment>).
      SELECT SINGLE patient_id,
                patient_code
           FROM zinit_assess_v2
           WHERE patient_code = @<fs_assessment>-patientcode INTO @DATA(ls_check).

      IF ls_check IS NOT INITIAL.
        APPEND VALUE #(
          %key = <fs_assessment>-%key
          %element-patientcode = if_abap_behv=>mk-on
          %msg = new_message_with_text(
            text     = 'This Admission ID has already used'
            severity = if_abap_behv_message=>severity-error
          )
        ) TO reported-initialassessment.
        APPEND VALUE #(
            %key = <fs_assessment>-%key
         ) TO failed-initialassessment .

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
