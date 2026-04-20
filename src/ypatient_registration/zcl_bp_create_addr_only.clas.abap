CLASS zcl_bp_create_addr_only DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BP_CREATE_ADDR_ONLY IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

*  Declarations """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zpatient_reg_scom=>tys_a_business_partner_addre_2 AS Address.
    TYPES:   _AddressUsage TYPE  zpatient_reg_scom=>tys_a_bu_pa_address_usage_type,
           END OF ty_s_deep_create.
    DATA:
      ls_business_data  TYPE zpatient_reg_scom=>tys_a_business_partner_addre_2,
      ls_bupausage_data TYPE zpatient_reg_scom=>tys_a_bu_pa_address_usage_type,
      ls_deepBupa       TYPE ty_s_deep_create,
*      ls_business_data TYPE ,
      lo_http_client    TYPE REF TO if_web_http_client,
      lo_client_proxy   TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request        TYPE REF TO /iwbep/if_cp_request_create,
      lo_response       TYPE REF TO /iwbep/if_cp_response_create.

*      """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    TRY.
        DATA(v_guid) = cl_system_uuid=>if_system_uuid_static~create_uuid_c32( ).
      CATCH cx_uuid_error INTO DATA(r_uuid_exc).
    ENDTRY.
    TRY.
        " Create http client
        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = 'ZTEST' ).
          CATCH cx_http_dest_provider_error.
            "handle exception
        ENDTRY.
*                                             comm_system_id = '<Comm System Id>'
*                                             service_id     = '<Service Id>' ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZPATIENT_REG_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.

* Prepare business data




* Prepare business data
        ls_business_data = VALUE #(
                  business_partner            = '14031'
*                  address_id                  = '123'
                  validity_start_date         = 20240923123000
                  validity_end_date           = 99990101123000
                  address_uuid                = v_guid
                  country                     = 'IN'
                  language                    = 'EN'
                  postal_code                 = '733121'
                  region                      = 'WB'
                  street_name                 = 'TEST'
                   ).

        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_BUSINESS_PARTNER_ADDRESS' )->create_request_for_create( ).

        " Set the business data for the created entity
        lo_request->set_business_data( ls_business_data ).

        " Execute the request
        lo_response = lo_request->execute( ).

        " Get the after image
*lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        " Handle remote Exception
        " It contains details about the problems of your http(s) connection


      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        " Handle Exception

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.
ENDCLASS.
