CLASS zcl_debit_memo_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES : if_oo_adt_classrun.

    TYPES: tt_pricing_deep_create TYPE STANDARD TABLE OF yipd_posting_bill_scom=>tys_a_debit_memo_req_item_pr_2 WITH NON-UNIQUE
         DEFAULT KEY. " tys_a_debit_memo_req_item_pr_2
    TYPES: BEGIN OF ty_s_deep_item_create.
             INCLUDE TYPE yipd_posting_bill_scom=>tys_a_debit_memo_request_ite_2 AS item.
    TYPES:   to_pricing_element TYPE  tt_pricing_deep_create.
    TYPES: END OF ty_s_deep_item_create.
    TYPES: tt_deep_item_create TYPE TABLE OF ty_s_deep_item_create.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    TYPES: BEGIN OF ty_s_partner_create.
             INCLUDE TYPE yipd_posting_bill_scom=>tys_a_debit_memo_req_partner_t AS partner.
    TYPES: END OF ty_s_partner_create.

    TYPES: tt_deep_partner_create TYPE TABLE OF ty_s_partner_create.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE yipd_posting_bill_scom=>tys_a_debit_memo_request_type AS header.
    TYPES   to_item TYPE TABLE OF ty_s_deep_item_create WITH NON-UNIQUE DEFAULT KEY.
    TYPES   to_partner TYPE TABLE OF ty_s_partner_create WITH NON-UNIQUE DEFAULT KEY. "14.04.2026
    TYPES: END OF ty_s_deep_create.
    TYPES: ty_vbeln TYPE c LENGTH 10.
    TYPES: ty_line_item TYPE c LENGTH 6.


*     DATA: lt_partner TYPE TABLE OF yipd_posting_bill_scom=>tys_a_debit_memo_req_partner_t,
*          ls_partner TYPE yipd_posting_bill_scom=>tys_a_debit_memo_req_partner_t.


    METHODS: create_debitmemo
      IMPORTING
                ls_header     TYPE yipd_posting_bill_scom=>tys_a_debit_memo_request_type
                lt_item       TYPE tt_deep_item_create
                lt_partner    TYPE tt_deep_partner_create "14.04.2026
      EXPORTING
                lx_error      TYPE string
      RETURNING VALUE(result) TYPE ty_s_deep_create.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: comm_scenario             TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id                TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_DEBIT_MEMO_REST',
               currency                  TYPE c LENGTH 3 VALUE 'INR',
               condition_type_zpr0       TYPE c LENGTH 4 VALUE 'ZPR0',
               condition_type_zk07       TYPE c LENGTH 4 VALUE 'ZK07',
               pricing_procedure_step_10 TYPE c LENGTH 2 VALUE '10',
               cond_quant_unit           TYPE c LENGTH 2 VALUE 'EA',
               pricing_procedure_step_30 TYPE c LENGTH 2 VALUE '30'.
ENDCLASS.



CLASS ZCL_DEBIT_MEMO_API_HANDLER IMPLEMENTATION.


  METHOD create_debitmemo.

    DATA:
      ls_business_data TYPE ty_s_deep_create,
      ls_deep_data     TYPE ty_s_deep_create,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create.
*      lo_destination   TYPE REF TO if_http_destination.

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
                                                 proxy_model_id      = 'YIPD_POSTING_BILL_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.
        DATA it_debit_property TYPE TABLE OF string.
        DATA it_item_property TYPE TABLE OF string.
        DATA it_pricing_property TYPE TABLE OF string.
        DATA it_partner_property TYPE TABLE OF string.

        DATA: ls_credit_data TYPE yipd_posting_bill_scom=>tys_a_debit_memo_request_type.

        it_debit_property = VALUE #(
                                 ( |DEBIT_MEMO_REQUEST_TYPE|    )
                                 ( |SALES_ORGANIZATION| )
                                 ( |DISTRIBUTION_CHANNEL| )
                                 ( |ORGANIZATION_DIVISION| )
                                 ( |PRICING_DATE| )
                                 ( |TRANSACTION_CURRENCY| )
                                 ( |DEBIT_MEMO_REQUEST_DATE| )
                                 ( |SOLD_TO_PARTY| )
                                 ( |PURCHASE_ORDER_BY_CUSTOMER|    )
                                 ( |CUSTOMER_PURCHASE_ORDER_DA|    )
                                 ( |SDDOCUMENT_REASON|    )
*                                 ( |CUSTOMER_TAX_CLASSIFICATIO| )

                                                 ).
        it_item_property = VALUE #(
                         ( |DEBIT_MEMO_REQUEST_ITEM| )
                         ( |MATERIAL| )
                         ( |PRICING_DATE| )
                         ( |REQUESTED_QUANTITY| )
                         ( |REQUESTED_QUANTITY_UNIT| )
                         ( |MATERIAL_GROUP| )
                         ( |PLANT| )
                         ( |PROFIT_CENTER| )
*                         ( |PRODUCT_TAX_CLASSIFICATION| )
                                         ).
        it_pricing_property = VALUE #(
*                         ( |DEBIT_MEMO_REQUEST_ITEM| )
                         ( |PRICING_PROCEDURE_STEP| )
                         ( |CONDITION_TYPE| )
                         ( |CONDITION_RATE_VALUE| )
                         ( |CONDITION_CURRENCY| )
                         ( |CONDITION_QUANTITY_UNIT| )
                         ( |TRANSACTION_CURRENCY| )
                                         ).
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""14.04.2026
        it_partner_property = VALUE #(
                            ( |PARTNER_FUNCTION| )
                            ( |CUSTOMER| ) ).
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*        Prepare business data

        MOVE-CORRESPONDING ls_header TO ls_deep_data.
        ls_deep_data-to_item =  lt_item.
        ls_deep_data-to_partner =  lt_partner. "14.04.2026
*        LOOP AT lt_item INTO data(ls_item).
*
*        ENDLOOP.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_DEBIT_MEMO_REQUEST' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_debit_property  ).
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""" 14.04.2026
        lo_data_description_node->add_child( 'TO_PARTNER' )->set_properties( it_partner_property ).
        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        lo_data_description_node->add_child( 'TO_ITEM' )->set_properties( it_item_property )->add_child( 'TO_PRICING_ELEMENT' )->set_properties( it_pricing_property ).
        lo_request->set_deep_business_data(
                is_business_data    = ls_deep_data
                io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.
      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(lx_error_text) = lx_remote->get_longtext(  ).
        lx_error = lx_error_text.
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        lx_error = lx_gateway->get_longtext( ).

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

  ENDMETHOD.
ENDCLASS.
