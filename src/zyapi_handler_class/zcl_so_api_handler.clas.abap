CLASS zcl_so_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES: if_oo_adt_classrun.
    TYPES: tt_soi_deep_create TYPE STANDARD TABLE OF zopd_bill_scom=>tys_a_sales_order_item_type WITH NON-UNIQUE
           DEFAULT KEY.

************************************************************************ 16.04.2026
    TYPES: BEGIN OF ty_s_partner_create.
             INCLUDE TYPE zopd_bill_scom=>tys_a_sales_order_header_par_2 AS partner.
    TYPES: END OF ty_s_partner_create.
    TYPES: tt_deep_partner_create TYPE TABLE OF ty_s_partner_create.
**************************************************************************
    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zopd_bill_scom=>tys_a_sales_order_type AS so.
    TYPES to_item TYPE tt_soi_deep_create.
    TYPES to_partner TYPE TABLE OF ty_s_partner_create WITH NON-UNIQUE DEFAULT KEY. "16.04.2026
    TYPES: END OF ty_s_deep_create.

    METHODS: socreate
      IMPORTING ls_so_data    TYPE zopd_bill_scom=>tys_a_sales_order_type
                lt_item_data  TYPE tt_soi_deep_create
                lt_partner    TYPE tt_deep_partner_create "16.04.2026
      EXPORTING
                lx_error      TYPE string
      RETURNING VALUE(result) TYPE ty_s_deep_create

      .
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_SALESORDER_REST'.
ENDCLASS.



CLASS ZCL_SO_API_HANDLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

  ENDMETHOD.


  METHOD socreate.
    DATA: ls_business_data TYPE ty_s_deep_create,
          ls_deep_data     TYPE ty_s_deep_create,
          lo_http_client   TYPE REF TO if_web_http_client,
          lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
          lo_request       TYPE REF TO /iwbep/if_cp_request_create,
          lo_response      TYPE REF TO /iwbep/if_cp_response_create.
    TRY.
        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                                comm_scenario  = comm_scenario
                                                                service_id     = service_id
                   ).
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
        DATA it_so_property TYPE TABLE OF string.
        DATA it_item_property TYPE TABLE OF string.
        DATA it_partner_property TYPE TABLE OF string.
        it_so_property = VALUE #(
                                ( |SALES_ORDER_TYPE|    )
*                                ( |SDDOCUMENT_REASON|    )
                                ( |SALES_ORGANIZATION|    )
                                ( |DISTRIBUTION_CHANNEL|  )
                                ( |ORGANIZATION_DIVISION| )
                                ( |SOLD_TO_PARTY|        )
                                ( |SALES_ORDER_DATE|      )
                                ( |TRANSACTION_CURRENCY|  )
                                ( |PRICING_DATE|          )
*                                ( |ORIGINAL_PLANT|          )
                                ( |PURCHASE_ORDER_BY_CUSTOMER|          )
                                ( |CUSTOMER_PURCHASE_ORDER_DA|          )
                                ( |REQUESTED_DELIVERY_DATE|          )
                        ).
        it_item_property = VALUE #(
                                ( |SALES_ORDER_ITEM|        )
                                ( |MATERIAL|         )
                                ( |PRICING_DATE|             )
                                ( |REQUESTED_QUANTITY|       )
                                ( |REQUESTED_QUANTITY_UNIT| )
                                ( |MATERIAL_GROUP| )
                                ( |BILLING_DOCUMENT_DATE|     )
                                ( |PRODUCTION_PLANT|   )
                                ( |PROFIT_CENTER|   )
         ).
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""16.04.2026
        it_partner_property = VALUE #(
                            ( |PARTNER_FUNCTION| )
                            ( |CUSTOMER| ) ).
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        MOVE-CORRESPONDING ls_so_data TO ls_deep_data.
        ls_deep_data-to_item = lt_item_data.
        ls_deep_data-to_partner =  lt_partner. "16.04.2026
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_so_property  ).
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""" 16.04.2026
        lo_data_description_node->add_child( 'TO_PARTNER' )->set_properties( it_partner_property ).
        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        lo_data_description_node->add_child( 'TO_ITEM' )->set_properties( it_item_property ).
        lo_request->set_deep_business_data(
                is_business_data    = ls_deep_data
                io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.
      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        lx_error = lx_remote->get_longtext(  ).
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        lx_error = lx_gateway->get_longtext( ).
      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        RAISE SHORTDUMP lx_web_http_client_error.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
