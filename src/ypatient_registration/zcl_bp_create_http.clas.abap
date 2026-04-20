CLASS zcl_bp_create_http DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BP_CREATE_HTTP IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA:
      lt_business_data TYPE TABLE OF zpatient_reg_scom=>tys_a_business_partner_type,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_read_list,
      lo_response      TYPE REF TO /iwbep/if_cp_response_read_lst.

*DATA:
* lo_filter_factory   TYPE REF TO /iwbep/if_cp_filter_factory,
* lo_filter_node_1    TYPE REF TO /iwbep/if_cp_filter_node,
* lo_filter_node_2    TYPE REF TO /iwbep/if_cp_filter_node,
* lo_filter_node_root TYPE REF TO /iwbep/if_cp_filter_node,
* lt_range_BUSINESS_PARTNER TYPE RANGE OF <element_name>,
* lt_range_CUSTOMER TYPE RANGE OF <element_name>.



    TRY.
        " Create http client Using Communication Arrangement
        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = 'ZBPA2X_CS_BUPA' "  'SAP_COM_0008'  -> for BP
                                                         comm_system_id = 'ZBPA2X_OBS_BUPA_REST'
*                                                     service_id     = '<Service Id>'
                                                         ).
          CATCH cx_http_dest_provider_error INTO DATA(lx_httpprovid).
            "handle exception
        ENDTRY.
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

*         Create HTTP client Using Destination

*        TRY.
*            data(lo_destination) = cl_http_destination_provider=>create_by_cloud_destination(
*            i_name = 'MY414796'
*            i_authn_mode = if_a4c_cp_service=>user_propagation
**        i_ = if_a4c_cp_service=>service_specific
*            ).
*          CATCH cx_http_dest_provider_error INTO data(lx_dest).
*            "handle exception
*        ENDTRY.
*        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).


         "CreateHTTP URL connection



        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZPATIENT_REG_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.


        " Navigate to the resource and create a request for the read operation
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_BUSINESS_PARTNER' )->create_request_for_read( ).

        lo_request->set_top( 50 )->set_skip( 0 ).

        " Execute the request and retrieve the business data
        lo_response = lo_request->execute( ).
        lo_response->get_business_data( IMPORTING et_business_data = lt_business_data ).

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        " Handle remote Exception
        " It contains details about the problems of your http(s) connection

      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        " Handle Exception

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.


*      CATCH cx_http_dest_provider_error.
        "handle exception
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
