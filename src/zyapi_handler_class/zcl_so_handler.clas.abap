CLASS zcl_so_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
*  METHODS: ls_header
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SO_HANDLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
*  TYPES: tt_soi_deep_create TYPE STANDARD TABLE OF /itapc1/a_salesorderitem WITH NON-UNIQUE DEFAULT KEY.
    DATA:
      ls_business_data TYPE zopd_bill_scom=>tys_a_sales_order_type,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create.
    TYPES:BEGIN OF ty_salesorderitem,
            salesorder     TYPE zopd_bill_scom=>tys_a_sales_order_type-sales_order,
            salesorderitem TYPE zopd_bill_scom=>tys_a_sales_order_item_type-sales_order_item,
          END OF ty_salesorderitem.
    DATA salesorderitem_key TYPE zopd_bill_scom=>tys_a_sales_order_item_type.
    DATA salesorderitem TYPE ty_salesorderitem.
    DATA salesorderitems TYPE TABLE OF ty_salesorderitem.

    DATA   selected_properties  TYPE /iwbep/if_cp_runtime_types=>ty_t_property_path.
    APPEND 'SALES_ORDER' TO  selected_properties .
    APPEND 'SALES_ORDER_ITEM' TO  selected_properties .

    TRY.
        " Create http client
        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                     comm_scenario  = 'ZCSCEN_API_HANDLE'
                                                      ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZOPD_BILL_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.
        out->write( 'read key values of one order item' ).
*        DATA(readlist_request) = lo_client_proxy->create_resource_for_entity_set( 'A_SALESORDERITEM' )->create_request_for_read( ).
        DATA(readlist_request) = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER_ITEM' )->create_request_for_read( ).
*        readlist_request->set_top( 1 )->set_skip( 0 ).
        readlist_request->set_select_properties( it_select_property = selected_properties ).
        DATA(readlist_response) = readlist_request->execute( ).
        readlist_response->get_business_data( IMPORTING et_business_data = salesorderitems ).
        salesorderitem_key = VALUE #( sales_order     = '0000000009'
                                     sales_order_item = '000010').

*        out->write( |read single salesorder{ salesorderitems[ 1 ]-salesorder }| ).
        out->write( |read single salesorder item{ salesorderitem_key-sales_order }| ).
        DATA(read_request) = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER_ITEM' )->navigate_with_key( salesorderitem_key )->create_request_for_read( ).
        DATA(read_response) = read_request->execute( ).
        read_response->get_business_data( IMPORTING es_business_data = salesorderitem ).
      CATCH /IWBEP/CX_CP_REMOTE INTO data(lx_remote).
      CATCH /iwbep/cx_gateway INTO data(lx_prop).
      CATCH  cx_web_http_client_error  INTO DATA(lx_clienterror).
        "handle exception
      CATCH cx_http_dest_provider_error INTO DATA(lx_desterror).
        "handle exception
    ENDTRY.


  ENDMETHOD.
ENDCLASS.
