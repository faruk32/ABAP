CLASS zcl_api_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: api_call.
ENDCLASS.



CLASS ZCL_API_DATA IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
  DATA: application_log           TYPE REF TO if_bali_log,
          application_log_free_text TYPE REF TO if_bali_free_text_setter.
   TRY.
    api_call( ).
    application_log = cl_bali_log=>create_with_header(
                        header = cl_bali_header_setter=>create( object = 'ZHCMAPI' " Use your custom log object/subobject
                                                                subobject = 'PUSH' ) ).
    application_log_free_text = cl_bali_free_text_setter=>create(
                                    severity = if_bali_constants=>c_severity_information " Or c_severity_success
                                    text     = 'Data pushed successfully.' ).

    application_log->add_item( item = application_log_free_text ).
    cl_bali_log_db=>get_instance( )->save_log(
        log                        = application_log
        assign_to_current_appl_job = abap_true  ).



* SOC

DATA: lo_destination TYPE REF TO if_http_destination,
      lo_client      TYPE REF TO if_web_http_client,
      lo_response    TYPE REF TO if_web_http_response,
      lv_response    TYPE string,
      lv_json        TYPE string,
      lv_error       TYPE string.

TRY.

    " 1. Get HTTP Destination
    lo_destination =
      cl_http_destination_provider=>create_by_comm_arrangement(
        comm_scenario = 'YY1_API_TOEKN'
        service_id    = 'YY1_API_WITH_TOEKN' ).

    " 2. Create Web HTTP Client
    lo_client =
      cl_web_http_client_manager=>create_by_http_destination(
        i_destination = lo_destination ).

    " 3. Set HTTP Method
    " will be added at the time of execution

    " 4. Set URI Path (if not fully maintained in arrangement)
    lo_client->get_http_request( )->set_uri_path(
      '/api/sapintegration/generate-token' ).

    " 5. Build JSON Pay-load
    lv_json = ||.

    " 6. Set Headers
    lo_client->get_http_request( )->set_header_field(
      i_name  = 'Content-Type'
      i_value = 'application/json' ).

    lo_client->get_http_request( )->set_header_field(
      i_name  = 'Accept'
      i_value = 'application/json' ).

    lo_client->get_http_request( )->set_header_field(
      i_name  = 'X-Event-Source'
      i_value = 'DESUN-HIS' ).

    lo_client->get_http_request( )->set_header_field(
      i_name  = 'X-Webhook-Version'
      i_value = 'v1' ).

    lo_client->get_http_request( )->set_header_field(
      i_name  = 'X-Request-Client-Id'
      i_value = 'DESUN-WHK-20250618-000892-RCID' ).

    lo_client->get_http_request( )->set_header_field(
      i_name  = 'X-Request-Secret-Id'
      i_value = 'DESUN-WHK-20250618-000892-RSID' ).

    " 7. Attach JSON Body
    lo_client->get_http_request( )->set_text( lv_json ).

    " 8. Execute Request
    lo_response = lo_client->execute( i_method = if_web_http_client=>post ).

    " 9. Read Response
    lv_response = lo_response->get_text( ).

  CATCH cx_web_http_client_error INTO DATA(lx_http).

  CATCH cx_http_dest_provider_error INTO DATA(lx_dest).
    lv_error = lx_dest->get_text( ).

ENDTRY.


* EOC

    CATCH cx_root INTO DATA(lx_error).
        " Log the error message to the Application Log
*        application_log = cl_bali_log=>create_with_header(
*                               header = cl_bali_header_setter=>create( object = 'ZSAMPLE_DATA'
*                                                                       subobject = 'INSERT' ) ).
*        application_log_free_text = cl_bali_free_text_setter=>create(
*                                        severity = if_bali_constants=>c_severity_error
*                                        text     = |Error inserting data: { lx_error->get_text( ) }| ).
*
*        application_log->add_item( item = application_log_free_text ).
*        cl_bali_log_db=>get_instance( )->save_log(
*            log                        = application_log
*            assign_to_current_appl_job = abap_true  ).

        " Re-raise the exception to signal job failure to the framework
*        RAISE EXCEPTION TYPE cx_apj_rt_exec_object
*          EXPORTING
*            previous = lx_error.

    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
  ENDMETHOD.


  METHOD api_call.

  ENDMETHOD.
ENDCLASS.
