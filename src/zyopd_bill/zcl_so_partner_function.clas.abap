CLASS zcl_so_partner_function DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: tt_item_create TYPE STANDARD TABLE OF zopd_bill_scom=>tys_a_sales_order_item_partn_3 WITH NON-UNIQUE DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3.
    TYPES: END OF ty_s_deep_create.
    METHODS: partnerchange
      IMPORTING lt_key        TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3
                lt_item       TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3
      RETURNING VALUE(result) TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
          service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_SALESORDER_REST'.
ENDCLASS.



CLASS ZCL_SO_PARTNER_FUNCTION IMPLEMENTATION.


  METHOD partnerchange.


    DATA:
      ls_business_data TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3,
      ls_entity_key    TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_resource      TYPE REF TO /iwbep/if_cp_resource_entity,
      lo_request       TYPE REF TO /iwbep/if_cp_request_update,
      lo_response      TYPE REF TO /iwbep/if_cp_response_update,
      ls_deep_data     TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3.



    TRY.
        " Create http client

        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = comm_scenario
                                                         service_id     = service_id ).
          CATCH cx_http_dest_provider_error.
            "handle exception
        ENDTRY.

        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZOPD_BILL_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.
*        DATA it_key_property TYPE TABLE OF string.
*        DATA it_item_property TYPE TABLE OF string.
*
*        it_key_property = VALUE #(
*                                ( |SALES_ORDER|       )
*                                ( |SALES_ORDER_ITEM|  )
*                                ( |PARTNER_FUNCTION|  )
*                        ).
*
*
*        it_item_property = VALUE #(
*                                ( |SALES_ORDER|        )
*                                ( |SALES_ORDER_ITEM|   )
*                                ( |PARTNER_FUNCTION|   )
*                                ( |CUSTOMER|           )
*         ).
*
*        MOVE-CORRESPONDING lt_key TO ls_entity_key.
*        MOVE-CORRESPONDING lt_item TO ls_business_data.

" Set entity key
ls_entity_key = VALUE #(
          sales_order       = lt_key-sales_order
          sales_order_item  = lt_key-sales_order_item
          partner_function  = lt_key-partner_function ).

" Prepare the business data
ls_business_data = VALUE #(
          sales_order                 = lt_item-sales_order
          sales_order_item            = lt_item-sales_order_item
          partner_function            = lt_item-partner_function
          partner_function_internal   = ''
          customer                    = lt_item-customer
          supplier                    = ''
          personnel                   = ''
          contact_person              = ''
          reference_business_partner  = ''
          address_id                  = ''
          vatregistration             = '' ).

        " Navigate to the resource and create a request for the update operation
        lo_resource = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER_ITEM_PARTNER' )->navigate_with_key( ls_entity_key ).
        lo_request = lo_resource->create_request_for_update( /iwbep/if_cp_request_update=>gcs_update_semantic-put ).


*        lo_request->set_business_data( ls_business_data ).
        lo_request->set_business_data( ls_business_data ).

        " Execute the request and retrieve the business data
        lo_response = lo_request->execute( ).

        " Get updated entity
*CLEAR ls_business_data.
*lo_response->get_business_data( importing es_business_data = ls_business_data ).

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
