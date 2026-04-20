CLASS zcl_bp_create DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
*    INTERFACES if_apj_dt_exec_object .
*    INTERFACES if_apj_rt_exec_object .
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_BP_CREATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.


        DATA:
          ls_business_data TYPE zpatient_reg_scom=>tys_a_business_partner_type,
          lo_http_client   TYPE REF TO if_web_http_client,
          lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
          lo_request       TYPE REF TO /iwbep/if_cp_request_create,
          lo_response      TYPE REF TO /iwbep/if_cp_response_create.

        TRY.
            " Create http client
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = 'ZCSCEN_API_HANDLE'

                                                          ).
            lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
            lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
              EXPORTING
                 is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                     proxy_model_id      = 'ZPATIENT_REG_SCOM'
                                                     proxy_model_version = '0001' )
                io_http_client             = lo_http_client
                iv_relative_service_root   = '' ).

            ASSERT lo_http_client IS BOUND.

            TRY.
                DATA(v_guid) = cl_system_uuid=>if_system_uuid_static~create_uuid_c32( ).
              CATCH cx_uuid_error INTO DATA(r_uuid_exc).
            ENDTRY.

            ls_business_data = VALUE #(
                     business_partner_category   = '1'

                     business_partner_grouping   = 'ZTPA'
                     business_partner_uuid       = v_guid
                     correspondence_language     = 'EN'
                     last_name                   = 'MM TEST Res'
   ).
*   Changing Start from here ---------------------------------------

            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_BUSINESS_PARTNER' )->create_request_for_create( ).

            lo_request->set_business_data( ls_business_data ).

            lo_response = lo_request->execute( ).

            DATA: lw_business_data LIKE ls_business_data.

            lo_response->get_business_data( IMPORTING es_business_data =  lw_business_data ).

            out->write( |Business Partner Created Successfuly: { lw_business_data-business_partner } is The BP | ).
          CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
            " Handle remote Exception
            " It contains details about the problems of your http(s) connection


          CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
            " Handle Exception

          CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
            " Handle Exception
            RAISE SHORTDUMP lx_web_http_client_error.

          CATCH cx_http_dest_provider_error.
            "handle exception

        ENDTRY.


  ENDMETHOD.
ENDCLASS.
