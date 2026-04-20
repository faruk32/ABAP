CLASS lhc_zhims_i_ipd_cons_visit__1 DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_cons_visit_detlitm RESULT result.

ENDCLASS.

CLASS lhc_zhims_i_ipd_cons_visit__1 IMPLEMENTATION.

  METHOD get_instance_features.
    " 2. Get User Business Partner ID
    TRY.
        DATA(userid) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        RETURN.
    ENDTRY.

    DATA(lv_cbuserid) = 'CB' && userid.

    READ ENTITIES OF zhims_i_ipd_cons_visit_detlhd IN LOCAL MODE
    ENTITY zhims_i_ipd_cons_visit_detlitm
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_visititm).
    LOOP AT lt_visititm INTO DATA(ls_visititm).
      APPEND VALUE #(
       %tky = ls_visititm-%tky
          %field-remarks =  COND #( WHEN ls_visititm-zcreatedby =  lv_cbuserid

                                         THEN if_abap_behv=>fc-f-unrestricted
                                         ELSE if_abap_behv=>fc-f-read_only )
          ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_cons_visit_det DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_cons_visit_detlhd RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_cons_visit_detlhd RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_cons_visit_detlhd RESULT result.
    METHODS doctorvisitdtel FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_cons_visit_detlhd~doctorvisitdtel RESULT result.

    METHODS addpatient FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_cons_visit_detlhd~addpatient.

    METHODS printdetailvisit FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_cons_visit_detlhd~printdetailvisit.
    METHODS precheck_doctorvisitdtel FOR PRECHECK
      IMPORTING keys FOR ACTION zhims_i_ipd_cons_visit_detlhd~doctorvisitdtel.
************************FOR PRINT**********************************************
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

**********************************************************************

ENDCLASS.

CLASS lhc_zhims_i_ipd_cons_visit_det IMPLEMENTATION.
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
  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD doctorvisitdtel.
    DATA: ls_doc_log TYPE zipd_doc_consult.
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    TRY.
        DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime1).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(sys_time).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(sys_date).
    TRY.
        DATA(userid) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        RETURN.
    ENDTRY.

    DATA(lv_cbuserid) = 'CB' && userid.

    " 3. Select Data
    SELECT SINGLE *
      FROM zdoctor_sign
      WHERE doctoruserid = @lv_cbuserid
      INTO @DATA(ls_doctor).

    SELECT MAX( slno ) FROM   zipd_doc_consult
    WHERE patient_id = @<ls_keys>-patient_id AND adm_id = @<ls_keys>-adm_id
    INTO @DATA(max_slno).
    ls_doc_log-patient_id    = <ls_keys>-patient_id.
    ls_doc_log-adm_id        = <ls_keys>-adm_id.
    ls_doc_log-slno          = max_slno + 1.
    ls_doc_log-vdate         = sys_date .
    ls_doc_log-vtime         = sys_time .
    ls_doc_log-docreg        =  ls_doctor-doctorid.
    ls_doc_log-docname       =  ls_doctor-doctorname.
*    ls_doc_log-doctype       =
    ls_doc_log-remarks       = <ls_keys>-%param-remarks.
    ls_doc_log-zcreatedby    = lv_cbuserid.
    ls_doc_log-zcreatedat    = systime1.

    MODIFY ENTITIES OF zhims_i_ipd_cons_visit_detlhd IN LOCAL MODE
ENTITY zhims_i_ipd_cons_visit_detlhd
 CREATE BY \_condtl
   AUTO FILL CID
   FIELDS ( patient_id adm_id slno docname docreg vdate vtime remarks zcreatedby zcreatedat )
   WITH VALUE #(
       ( %is_draft = <ls_keys>-%is_draft
        %key   = <ls_keys>-%key
        %target   = VALUE #(
           (  %is_draft = <ls_keys>-%is_draft
                       patient_id   = ls_doc_log-patient_id
                       adm_id       = ls_doc_log-adm_id
                       slno         = ls_doc_log-slno
                       docname      = ls_doc_log-docname
                       docreg       = ls_doc_log-docreg
                       vdate        = ls_doc_log-vdate
                       vtime        = ls_doc_log-vtime
                       remarks      = ls_doc_log-remarks
                       zcreatedby   = ls_doc_log-zcreatedby
                       zcreatedat   = ls_doc_log-zcreatedat
             %control = VALUE #(
                     patient_id    = if_abap_behv=>mk-on
                     adm_id        = if_abap_behv=>mk-on
                     slno          = if_abap_behv=>mk-on
                     docname       = if_abap_behv=>mk-on
                     docreg        = if_abap_behv=>mk-on
                     vdate         = if_abap_behv=>mk-on
                     vtime         = if_abap_behv=>mk-on
                     remarks       = if_abap_behv=>mk-on
                     zcreatedby    = if_abap_behv=>mk-on
                     zcreatedat    = if_abap_behv=>mk-on
             )
           )
         )
       )
   )
       REPORTED DATA(it_reported)
       FAILED DATA(it_failed)
       MAPPED DATA(it_mapped).

    " G. Populate Result (Required for 'result [1] $self')
    " We use CORRESPONDING #( k-%tky ) because %param in 'result' expects the Entity structure,
    " while 'k' contains the Action Parameter structure.
    result = VALUE #( FOR k IN keys ( %tky = k-%tky %param = CORRESPONDING #( k-%tky ) ) ).

    " H. Success Message
    IF it_failed IS INITIAL.
      APPEND VALUE #(
        %tky = <ls_keys>-%tky
        %msg = new_message_with_text(
                 severity = if_abap_behv_message=>severity-information
                 text     = 'Visit Details Saved Successfully'
               )
      ) TO reported-zhims_i_ipd_cons_visit_detlhd.
    ENDIF.
  ENDMETHOD.

  METHOD addpatient.
    DATA: lt_adm TYPE TABLE FOR READ RESULT zhims_i_ipd_adm.
    DATA: userid TYPE string.

    " 1. Read Keys (Taking the first one as per your snippet)
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " 2. Get User Business Partner ID
    TRY.
        userid = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        RETURN.
    ENDTRY.

    DATA(lv_cbuserid) = 'CB' && userid.

    " 3. Select Doctor Name
    SELECT SINGLE doctorname FROM zdoctor_sign
      WHERE doctoruserid = @lv_cbuserid
      INTO @DATA(lv_doctor_name).

    IF sy-subrc <> 0.
      " Optional: Handle case where doctor is not found
      RETURN.
    ENDIF.

    " 4. Read Current State of the Entity (Use LOCAL MODE for internal logic)
    READ ENTITIES OF zhims_i_ipd_adm
      ENTITY zhims_i_ipd_adm
      ALL FIELDS WITH VALUE #( ( adm_id = <ls_keys>-%param-admid patient_id = <ls_keys>-%param-patientid ) )
      RESULT lt_adm.

    " 5. Loop through the result (usually 1 record) and Check Slots
    LOOP AT lt_adm ASSIGNING FIELD-SYMBOL(<ls_adm>).

      IF <ls_adm>-adm_under IS INITIAL.
        " Slot 1 is Empty -> Update adm_under
        MODIFY ENTITIES OF zhims_i_ipd_adm
          ENTITY zhims_i_ipd_adm
          UPDATE FIELDS ( adm_under )
          WITH VALUE #( ( %tky = <ls_adm>-%tky adm_under = lv_doctor_name ) )
         MAPPED DATA(lt_mapped_mu)
        FAILED DATA(lt_failed_mu)
        REPORTED DATA(lt_reported_mu).

      ELSEIF <ls_adm>-adm_under2 IS INITIAL.
        " Slot 2 is Empty -> Update adm_under2
        MODIFY ENTITIES OF zhims_i_ipd_adm
          ENTITY zhims_i_ipd_adm
          UPDATE FIELDS ( adm_under2 )
          WITH VALUE #( ( %tky = <ls_adm>-%tky adm_under2 = lv_doctor_name ) )
          MAPPED lt_mapped_mu
          FAILED lt_failed_mu
          REPORTED lt_reported_mu.

      ELSEIF <ls_adm>-adm_under3 IS INITIAL.
        " Slot 3 is Empty -> Update adm_under3
        MODIFY ENTITIES OF zhims_i_ipd_adm
          ENTITY zhims_i_ipd_adm
          UPDATE FIELDS ( adm_under3 )
          WITH VALUE #( ( %tky = <ls_adm>-%tky adm_under3 = lv_doctor_name ) )
          MAPPED lt_mapped_mu
          FAILED lt_failed_mu
          REPORTED lt_reported_mu.

      ELSEIF <ls_adm>-adm_under4 IS INITIAL.
        " Slot 4 is Empty -> Update adm_under4
        MODIFY ENTITIES OF zhims_i_ipd_adm
          ENTITY zhims_i_ipd_adm
          UPDATE FIELDS ( adm_under4 )
          WITH VALUE #( ( %tky = <ls_adm>-%tky adm_under4 = lv_doctor_name ) )
          MAPPED lt_mapped_mu
          FAILED lt_failed_mu
          REPORTED lt_reported_mu.

      ELSEIF <ls_adm>-adm_under5 IS INITIAL.
        " Slot 5 is Empty -> Update adm_under5
        MODIFY ENTITIES OF zhims_i_ipd_adm
          ENTITY zhims_i_ipd_adm
          UPDATE FIELDS ( adm_under5 )
          WITH VALUE #( ( %tky = <ls_adm>-%tky adm_under5 = lv_doctor_name ) )
          MAPPED lt_mapped_mu
          FAILED lt_failed_mu
          REPORTED lt_reported_mu.

      ELSE.
        " All 5 Slots are Full -> Return Error

        " 1. Add to Failed
        APPEND VALUE #( %tky = <ls_adm>-%tky ) TO failed-zhims_i_ipd_cons_visit_detlhd.

        " 2. Add to Reported with Error Message
        APPEND VALUE #(
           %tky = <ls_adm>-%tky
           %msg = new_message_with_text(
                    severity = if_abap_behv_message=>severity-error
                    text     = 'All 5 Doctors are assigned'
                  )
        ) TO reported-zhims_i_ipd_cons_visit_detlhd.

      ENDIF.

    ENDLOOP.


  ENDMETHOD.

  METHOD printdetailvisit.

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
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
**********************************************************************
    TYPES:
      " --- 1. Structure for the Visit Row (VISIT_TAB) ---
      BEGIN OF ty_visit_row,
        date      TYPE zdate,          " or string depending on your requirement
        time      TYPE ztime,          " or string
        name      TYPE string,
        signature TYPE zattach,
        remarks   TYPE string,
      END OF ty_visit_row,

      " --- Table Type for Visit Row ---
      tt_visit_tab TYPE STANDARD TABLE OF ty_visit_row WITH DEFAULT KEY.

    TYPES:
      " --- 2. Structure for the Visit Delay Row (VISIT_DELAY_TAB) ---
      BEGIN OF ty_visit_delay_row,
        date_d      TYPE zdate,
        time_d      TYPE ztime,
        delaytime   TYPE string,
        name_d      TYPE string,
        signature_d TYPE zattach,
        remarks_d   TYPE string,
      END OF ty_visit_delay_row,

      " --- Table Type for Visit Delay Row ---
      tt_visit_delay_tab TYPE STANDARD TABLE OF ty_visit_delay_row WITH DEFAULT KEY.

    TYPES:
      " --- 3. Main Root Structure ---
      BEGIN OF ty_root,
        " Single Fields
        inp_no          TYPE string,
        pat_id          TYPE string,
        adm_date        TYPE zdate,
        adm_id          TYPE string,
        pat_name        TYPE string,
        adm_time        TYPE ztime,

        " Internal Tables
        visit_tab       TYPE tt_visit_tab,
        visit_delay_tab TYPE tt_visit_delay_tab,
      END OF ty_root.

    " --- Data Declaration Example ---
    DATA: gs_root TYPE ty_root.
    " Logic to separate visits based on 35-hour delay relative to Admission or Previous Visit
    " Prerequisites: keys (for READ ENTITIES) are available.

    " --- Logic to separate visits based on 36-hour delay ---

    TYPES: BEGIN OF ty_doc_tracker,
             docname TYPE string,     " Key: Doctor Name
             last_ts TYPE timestamp,  " Value: Last Visit Timestamp
           END OF ty_doc_tracker.

    DATA: lt_doc_tracker TYPE HASHED TABLE OF ty_doc_tracker WITH UNIQUE KEY docname,
          ls_doc_tracker LIKE LINE OF lt_doc_tracker.

    DATA: lv_adm_ts     TYPE timestamp,
          lv_curr_ts    TYPE timestamp,
          lv_prev_ts    TYPE timestamp,
          lv_diff_sec   TYPE tzntstmpl,
          lv_hours      TYPE i,
          lv_minutes    TYPE i,
          lv_delay_text TYPE string.

    " 36 Hours in Seconds (36 * 60 * 60)
    CONSTANTS: lc_delay_36h TYPE i VALUE 129600.

    " 1. Get User Timezone
    TRY.
        DATA(lv_user_tz) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        lv_user_tz = 'UTC'. " Fallback
    ENDTRY.

    " 2. Read Data from CDS Views
    READ ENTITIES OF zhims_i_ipd_cons_visit_detlhd IN LOCAL MODE
      ENTITY zhims_i_ipd_cons_visit_detlhd
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_adm_dtl)
      ENTITY zhims_i_ipd_cons_visit_detlhd BY \_condtl
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_visit_dtl).

    " --- 3. Establish Baseline (Admission Timestamp) ---
    READ TABLE lt_adm_dtl ASSIGNING FIELD-SYMBOL(<ls_adm>) INDEX 1.
    IF sy-subrc = 0.
      CONVERT DATE <ls_adm>-adm_date TIME <ls_adm>-adm_time
        INTO TIME STAMP lv_adm_ts TIME ZONE lv_user_tz.

      " Map Header Data
      gs_root-pat_id   = <ls_adm>-patient_id.
      gs_root-adm_id   = <ls_adm>-adm_id.
      gs_root-inp_no   = <ls_adm>-adm_id.
      gs_root-pat_name = <ls_adm>-full_name.
      gs_root-adm_date = <ls_adm>-adm_date.
      gs_root-adm_time = <ls_adm>-adm_time.
    ELSE.
      CLEAR lv_adm_ts.
    ENDIF.

    " --- 4. Sort Visits Chronologically ---
    SORT lt_visit_dtl BY vdate ASCENDING vtime ASCENDING.

    " --- 5. Loop through Visits ---
    LOOP AT lt_visit_dtl INTO DATA(ls_visit).
      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @ls_visit-zcreatedby INTO @DATA(lv_sign).
      " A. Convert Current Visit to Timestamp
      CONVERT DATE ls_visit-vdate TIME ls_visit-vtime
        INTO TIME STAMP lv_curr_ts TIME ZONE lv_user_tz.

      " B. Determine 'Previous Timestamp' for THIS Doctor
      READ TABLE lt_doc_tracker INTO ls_doc_tracker
           WITH TABLE KEY docname = ls_visit-docname.

      IF sy-subrc = 0.
        " Existing doctor: Gap from their last visit
        lv_prev_ts = ls_doc_tracker-last_ts.
      ELSE.
        " New doctor (in this list): Gap from Admission
        lv_prev_ts = lv_adm_ts.
      ENDIF.

      " C. Calculate Difference in Seconds
      IF lv_prev_ts IS NOT INITIAL.
        TRY.
            lv_diff_sec = cl_abap_tstmp=>subtract(
                            tstmp1 = lv_curr_ts
                            tstmp2 = lv_prev_ts
                          ).
          CATCH cx_parameter_invalid_range cx_parameter_invalid_type.
            lv_diff_sec = 0.
        ENDTRY.
      ELSE.
        lv_diff_sec = 0.
      ENDIF.

      " D. Check 36-Hour Threshold
      IF lv_diff_sec > lc_delay_36h.

        " --- Logic for Delay Table (> 36 Hours) ---

        " Calculate HH:MM format
        lv_hours   = lv_diff_sec DIV 3600.
        lv_minutes = ( lv_diff_sec MOD 3600 ) DIV 60.

        " Format: e.g., '38:15'
        lv_delay_text = |{ lv_hours } Hours { lv_minutes WIDTH = 2 ALIGN = RIGHT PAD = '0' } Minutes|.

        APPEND VALUE #(
          date_d      = ls_visit-vdate
          time_d      = ls_visit-vtime
          name_d      = ls_visit-docname
          delaytime   = lv_delay_text   " Populating the calculated HH:MM
          remarks_d   = ls_visit-remarks

          signature_d = lv_sign
        ) TO gs_root-visit_delay_tab.

      ELSE.

        " --- Logic for Regular Table (<= 36 Hours) ---

        APPEND VALUE #(
          date      = ls_visit-vdate
          time      = ls_visit-vtime
          name      = ls_visit-docname
          remarks   = ls_visit-remarks
          signature = lv_sign
        ) TO gs_root-visit_tab.

      ENDIF.

      " E. Update Tracker for THIS Doctor
      ls_doc_tracker-docname = ls_visit-docname.
      ls_doc_tracker-last_ts = lv_curr_ts.

      INSERT ls_doc_tracker INTO TABLE lt_doc_tracker.
      IF sy-subrc <> 0.
        MODIFY TABLE lt_doc_tracker FROM ls_doc_tracker.
      ENDIF.

    ENDLOOP.
    DATA: ls_cookies_rcpt TYPE if_web_http_request=>cookies .
    DATA: base64encoder_rcpt TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.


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
    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main



**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2_rcpt) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DOC_CONSULT_VISIT_DTEL' ).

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
          json = lv_response2_rcpt
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data_rcpt IS BOUND.
          ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).
          __json2abap(
            EXPORTING
              ir_input_data = <data_rcpt>
            CHANGING
              cr_abap_data = rs_form_rcpt
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    TRY.

        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3_rcpt) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DOC_CONSULT_VISIT_DTEL/templates/ZIPD_DOC_CONSULT_VISIT_DTEL' ).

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
      json = lv_response3_rcpt
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).
    IF lr_data2_rcpt IS BOUND.
      ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_rcpt>
          CHANGING
            cr_abap_data = rs_template_rcpt
      ).
    ENDIF.

    DATA: lo_xml_conv2 TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv2 = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).


    CALL TRANSFORMATION zhims_trans_ipd_con_visit_dtel SOURCE root = gs_root  RESULT XML lo_xml_conv2.

    DATA(ls_output2) = lo_xml_conv2->get_output(  ).

    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*                iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output2
            iv_xdp_layout   = rs_template_rcpt-xdp_template
            is_options      = VALUE #(
              trace_level = 2 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace_rcpt)
            ev_pdf          = DATA(lv_pdf_rcpt)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.
    <ls_adm>-con_attachment = lv_pdf_rcpt.
    <ls_adm>-con_mimetype = 'APPLICATION/PDF'.

    CONCATENATE <ls_adm>-adm_id '.PDF' INTO <ls_adm>-con_filename.

    MODIFY ENTITIES OF zhims_i_ipd_cons_visit_detlhd IN LOCAL MODE
    ENTITY zhims_i_ipd_cons_visit_detlhd
    UPDATE FIELDS (  con_attachment con_mimetype con_filename )
    WITH CORRESPONDING #( lt_adm_dtl )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

  ENDMETHOD.

  METHOD precheck_doctorvisitdtel.
    DATA: lv_cbuserid TYPE string.

    " 1. Get Current User ID
    TRY.
        DATA(userid) = cl_abap_context_info=>get_user_business_partner_id( ).
        lv_cbuserid = 'CB' && userid.
      CATCH cx_abap_context_info_error.
        RETURN.
    ENDTRY.

    " 2. Loop over keys to handle specific Patient/Adm ID context per selected row
    LOOP AT keys INTO DATA(ls_key).

      " Fetch the LAST visit details for this user AND this specific Patient/Adm
      SELECT vdate, vtime, remarks
        FROM zipd_doc_consult
        WHERE zcreatedby = @lv_cbuserid
          AND patient_id = @ls_key-patient_id
          AND adm_id     = @ls_key-adm_id
        ORDER BY vdate DESCENDING, vtime DESCENDING
        INTO TABLE @DATA(lt_last_visit)
        UP TO 1 ROWS.

      READ TABLE lt_last_visit INTO DATA(ls_last_visit) INDEX 1.

      " 3. Construct the Confirmation Message
      DATA(lv_msg_text) = |No previous visit found for this patient. Really want to visit?|.

      IF sy-subrc = 0.
        " Found a previous visit: Show Date, Time, and Remarks
        lv_msg_text = |Last Visit: { ls_last_visit-vdate DATE = USER } { ls_last_visit-vtime TIME = USER } . Really want to visit?|.
      ENDIF.

      " 4. Return WARNING to Trigger Confirmation Dialog
      APPEND VALUE #(
        %tky = ls_key-%tky
        %msg = new_message_with_text(
                 severity = if_abap_behv_message=>severity-warning
                 text     = lv_msg_text
               )
      ) TO reported-zhims_i_ipd_cons_visit_detlhd.

    ENDLOOP.

  ENDMETHOD.


ENDCLASS.
