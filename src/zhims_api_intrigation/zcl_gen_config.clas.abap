CLASS zcl_gen_config DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun. " Required to run in Console
ENDCLASS.



CLASS ZCL_GEN_CONFIG IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    TRY.
    "============================================================
    " STEP 1: Generate Token
    "============================================================
    DATA(lo_token_destination) = cl_http_destination_provider=>create_by_url(
        'https://sap-integration.desunhospital.com/api/sap-integration/generate-token' ).

    DATA(lo_token_client) = cl_web_http_client_manager=>create_by_http_destination(
        lo_token_destination ).

    DATA(lo_token_request) = lo_token_client->get_http_request( ).

    lo_token_request->set_header_fields( VALUE #(
        ( name = 'X-Webhook-Version'    value = 'v1' )
        ( name = 'Accept'               value = 'application/json' )
        ( name = 'X-Event-Source'       value = 'DESUN-HIS' )
        ( name = 'X-Request-Client-Id'  value = 'DESUN-WHK-20250618-000892-RCID' )
        ( name = 'X-Request-Secret-Id'  value = 'DESUN-WHK-20250618-000892-RSID' )
    ) ).

    DATA(lo_token_response) = lo_token_client->execute( if_web_http_client=>post ).

    DATA(lv_token_status) = lo_token_response->get_status( ).
    DATA(lv_token_body)   = lo_token_response->get_text( ).

    out->write( |Token API Status: { lv_token_status-code }| ).
    out->write( |Token Response: { lv_token_body }| ).

    lo_token_client->close( ).

    "============================================================
    " STEP 2: Extract Token - using FIND PCRE (modern, non-deprecated)
    "============================================================
    DATA lv_token     TYPE string.
    DATA lv_offset    TYPE i.
    DATA lv_length    TYPE i.

    FIND PCRE '"Token":"([^"]+)"'
      IN lv_token_body
      MATCH OFFSET lv_offset
      MATCH LENGTH lv_length
      SUBMATCHES lv_token.

    IF sy-subrc <> 0 OR lv_token IS INITIAL.
        DATA(ls_table) = VALUE zapi_data_log(
            timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
            createdby = sy-uname
            url       = 'TOKEN'
            value     = ''
            status    = lv_token_status-code
            message   = 'ERROR: Could not extract token from response!'
        ).

        out->write( 'ERROR: Could not extract token from response!' ).
    ELSE.
        out->write( |Extracted Token: { lv_token }| ).
        "============================================================
        " STEP 3: Task a new Request using Token
        "============================================================
        DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
            'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=ADD_PHARMACY_INFO' ).

        DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
            lo_task_destination ).

        DATA(lo_task_request) = lo_task_client->get_http_request( ).

        lo_task_request->set_header_fields( VALUE #(
            ( name = 'Content-Type'   value = 'application/json' )
            ( name = 'Authorization'  value = |Bearer { lv_token }| )
        ) ).

        DATA(lv_payload) = `[` &&
          `{` &&
            `"ITEM":"ADD_PHARMACY_INFO",` &&
            `"UHID":"UHID4012132",` &&
            `"EPISODE_ID":"IPA4012132",` &&
            `"PATIENT_NAME":"Monojit Halder",` &&
            `"PAYER_GROUP":"ESIC SST - Kolkata",` &&
            `"MEDICINE_TYPE":"1st PHARMACY ",` &&
            `"MEDICINE_NAME":"Paracetamol",` &&
            `"MEDICINE_MRP":"100",` &&
            `"CONSUMPTION_DATE":"03-Feb-2026"` &&
          `}` &&
        `]`.

        lo_task_request->set_text( lv_payload ).

        DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).

        DATA(lv_task_status) = lo_task_response->get_status( ).
        DATA(lv_task_body)   = lo_task_response->get_text( ).

        out->write( |Task API Status: { lv_task_status-code }| ).
        out->write( |Task Response: { lv_task_body }| ).

        lo_task_client->close( ).

        ls_table = VALUE zapi_data_log(
          timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
          createdby = sy-uname
          url       = 'ADMIT_PATIENT_PHARMACY'
          value     = lv_payload
          status    = lv_task_status-code
          message   = 'SUCCESS'
        ).

    ENDIF.

  CATCH cx_root INTO DATA(lx_root).
    ls_table = VALUE zapi_data_log(
      timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
      createdby = sy-uname
      url       = 'NEW_PATIENT_ADMIT'
      value     = lv_payload
      status    = lv_task_status-code
      message   = |ERROR: { lx_root->get_longtext( ) }|
    ).
    out->write( |ERROR: { lx_root->get_longtext( ) }| ).
  ENDTRY.

  INSERT zapi_data_log FROM @ls_table.


*        "============================================================
*        " STEP 3: Task a new Request using Token
*        "============================================================
*        DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
*            'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=DISCHARGE_PATIENT' ).
*
*        DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
*            lo_task_destination ).
*
*        DATA(lo_task_request) = lo_task_client->get_http_request( ).
*
*        lo_task_request->set_header_fields( VALUE #(
*            ( name = 'Content-Type'   value = 'application/json' )
*            ( name = 'Authorization'  value = |Bearer { lv_token }| )
*        ) ).
*
*        DATA(lv_payload) = `[` &&
*          `{` &&
*            `"ITEM":"DISCHARGE_PATIENT",` &&
*            `"UHID":"UHID4012132",` &&
*            `"EPISODE_ID":"XIPA4001",` &&
*            `"DISCHARGE_DATE":"25-Feb-2026",` &&
*            `"DISCHARGE_TIME":"05:23 PM",` &&
*            `"BILL_NUMBER":"BILL8585"` &&
*          `}` &&
*        `]`.
*
*        lo_task_request->set_text( lv_payload ).
*
*        DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).
*
*        DATA(lv_task_status) = lo_task_response->get_status( ).
*        DATA(lv_task_body)   = lo_task_response->get_text( ).
*
*        out->write( |Task API Status: { lv_task_status-code }| ).
*        out->write( |Task Response: { lv_task_body }| ).
*
*        lo_task_client->close( ).
*
*        ls_table = VALUE zapi_data_log(
*          timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
*          createdby = sy-uname
*          url       = 'DISCHARGE_PATIENT'
*          value     = lv_payload
*          status    = lv_task_status-code
*          message   = 'SUCCESS'
*        ).


*        "============================================================
*        " STEP 3: Task a new Request using Token
*        "============================================================
*        DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
*            'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=PATIENT_BED_TRANSFER' ).
*
*        DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
*            lo_task_destination ).
*
*        DATA(lo_task_request) = lo_task_client->get_http_request( ).
*
*        lo_task_request->set_header_fields( VALUE #(
*            ( name = 'Content-Type'   value = 'application/json' )
*            ( name = 'Authorization'  value = |Bearer { lv_token }| )
*        ) ).
*
*        DATA(lv_payload) = `[` &&
*          `{` &&
*            `"ITEM":"PATIENT_BED_TRANSFER",` &&
*            `"UHID":"UHID4012132",` &&
*            `"EPISODE_ID":"XIPA4001",` &&
*            `"FROM_BED_NO":"BED001",` &&
*            `"FROM_WARD":"ICU",` &&
*            `"TO_BED_NO":"BED002",` &&
*            `"TO_WARD":"ICU",` &&
*            `"TRANSFER_DATE_TIME":"18-Jun-2025 00:26"` &&
*          `}` &&
*        `]`.
*
*        lo_task_request->set_text( lv_payload ).
*
*        DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).
*
*        DATA(lv_task_status) = lo_task_response->get_status( ).
*        DATA(lv_task_body)   = lo_task_response->get_text( ).
*
*        out->write( |Task API Status: { lv_task_status-code }| ).
*        out->write( |Task Response: { lv_task_body }| ).
*
*        lo_task_client->close( ).
*
*        ls_table = VALUE zapi_data_log(
*          timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
*          createdby = sy-uname
*          url       = 'PATIENT_BED_TRANSFER'
*          value     = lv_payload
*          status    = lv_task_status-code
*          message   = 'SUCCESS'
*        ).


*        "============================================================
*        " STEP 3: Task a new Request using Token
*        "============================================================
*        DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
*            'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=NEW_PATIENT_ADMIT' ).
*
*        DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
*            lo_task_destination ).
*
*        DATA(lo_task_request) = lo_task_client->get_http_request( ).
*
*        lo_task_request->set_header_fields( VALUE #(
*            ( name = 'Content-Type'   value = 'application/json' )
*            ( name = 'Authorization'  value = |Bearer { lv_token }| )
*        ) ).
*
*        DATA(lv_payload) = `[` &&
*          `{` &&
*            `"ITEM":"NEW_PATIENT_ADMIT",` &&
*            `"EPISODE_ID":"XIPA4001",` &&
*            `"UHID":"UHID008",` &&
*            `"PATIENT_NAME":"Mr. Shine Roy",` &&
*            `"HOSPITAL_NAME":"Desun Hospital Kolkata",` &&
*            `"IS_DEPENDENT":"N",` &&
*            `"BENEFICIARY_NAME":"",` &&
*            `"PAYER_GROUP":"ESIC Joka Test",` &&
*            `"ADMISSION_DATE":"25-Feb-26",` &&
*            `"ADMISSION_TIME":"05:00:00 PM",` &&
*            `"CURRENT_BED":"C05",` &&
*            `"WARD":"ESIC Ward"` &&
*          `}` &&
*        `]`.
*
*        lo_task_request->set_text( lv_payload ).
*
*        DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).
*
*        DATA(lv_task_status) = lo_task_response->get_status( ).
*        DATA(lv_task_body)   = lo_task_response->get_text( ).
*
*        out->write( |Task API Status: { lv_task_status-code }| ).
*        out->write( |Task Response: { lv_task_body }| ).
*
*        lo_task_client->close( ).
*
*        ls_table = VALUE zapi_data_log(
*          timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
*          createdby = sy-uname
*          url       = 'NEW_PATIENT_ADMIT'
*          value     = lv_payload
*          status    = lv_task_status-code
*          message   = 'SUCCESS'
*        ).






  ENDMETHOD.
ENDCLASS.
