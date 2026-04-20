CLASS zcl_ipd_spr_job_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
*    INTERFACES if_apj_rt_exec_object.
    INTERFACES:
*
      if_apj_rt_exec_object,
      if_apj_dt_exec_object.
*      if_oo_adt_classrun.
    .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_IPD_SPR_JOB_API IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
    "Minimal valid parameter definition – required even if not used
    et_parameter_def = VALUE if_apj_dt_exec_object=>tt_templ_def(
      ( selname = 'DUMMY'
      param_text = if_apj_dt_exec_object=>parameter
      mandatory_ind = abap_false
      )
    ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.


    TYPES: BEGIN OF ty_billdata,
             pcode           TYPE c LENGTH 10,
             ipdopdno        TYPE zadm_id,
             requisitionno   TYPE c LENGTH 12,
             requisitiondate TYPE c LENGTH 8,
             servicecode     TYPE c LENGTH 18,
             servicename     TYPE c LENGTH 100,
             servicecharge   TYPE zamount,
             casehistory     TYPE c LENGTH 200,
             remarks         TYPE c LENGTH 70,
             doctorname      TYPE c LENGTH 100,
             plant           TYPE c LENGTH 10,
           END OF ty_billdata.

    TYPES: BEGIN OF ty_finaldata,
             limsauthkey TYPE c LENGTH 13,
             data        TYPE STANDARD TABLE OF ty_billdata WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_finaldata.

    DATA: it_billdata TYPE STANDARD TABLE OF ty_billdata,
          wa_billdata TYPE ty_billdata.

    DATA: wa_finaldata TYPE ty_finaldata.

*    ***********************************************************
    DATA: ls_api_log TYPE zspr_api_log. "API Log Table update  26.11.2025

*    ***********************************************************
    DATA lv_date TYPE d.
    lv_date = cl_abap_context_info=>get_system_date( ).

    SELECT adm_id,  patientid, sprno, zdate, ztime, url, json, flag FROM zspr_api_log
    WHERE flag <> 'X' AND system_date = @lv_date INTO TABLE @DATA(it_final_lab).


    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_lab>).

*      DATA(ld_billdata) = /ui2/cl_json=>serialize( data          = <fs_lab>-json
**                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                     format_output = abap_true ).

      DATA http_header_fields2  TYPE if_web_http_request=>name_value_pairs  .
      http_header_fields2 = VALUE #(
                                    ( name = if_web_http_header=>content_type value =  |application/json|  ) ).

* ////////////////////////////////////////////////////////////// Add on 21.11.2025
      DATA(lv_system) = sy-sysid.
      DATA: lv_url TYPE string.
      DATA:http_response_api     TYPE REF TO if_web_http_response.

*          lv_url = 'http://115.243.59.41:8080/api/BillData '.
      lv_url = <fs_lab>-url.

* //////////////////////////////////////////////////////////////

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_api) =
            cl_http_destination_provider=>create_by_url( lv_url ). "Change on 21.11.2025
*            **************************************
*          DATA(lo_http_destination_api) =
*            cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/BillData ' ).
*           ***************************************

          "create HTTP client by destination
          DATA(lo_web_http_client_api) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ) .


          lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).


*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

          lo_web_http_client_api->get_http_request( )->set_text( i_text = <fs_lab>-json ).

*          ///////DATA(http_response_api) = lo_web_http_client_api->execute( if_web_http_client=>post ).
          http_response_api = lo_web_http_client_api->execute( if_web_http_client=>post ).
          DATA(lv_status) = http_response_api->get_status(  ).
*    DATA(http_status_code)  = lo_web_http_client->get_http_request( )->get_status( ).
          DATA(response_api)  =  lo_web_http_client_api->get_http_request( )->get_text( ).
          IF response_api IS NOT INITIAL AND lv_status-code = '200'.

            "Update Z-table
            UPDATE zspr_api_log
              SET flag = 'X'

              WHERE patientid = @<fs_lab>-patientid
              AND adm_id = @<fs_lab>-adm_id.

          ELSE.
            UPDATE zspr_api_log
           SET flag = ''
           WHERE patientid = @<fs_lab>-patientid
           AND adm_id = @<fs_lab>-adm_id.
          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).
*       out->write( error ).
          "error handling
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
