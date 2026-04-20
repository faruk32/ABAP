CLASS zcl_stock_transfer DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: tt_stock_item TYPE STANDARD TABLE OF YMATERIAL_DOCUMENT_SCOM=>tys_a_material_document_item_t WITH NON-UNIQUE
                        DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE YMATERIAL_DOCUMENT_SCOM=>tys_a_material_document_head_2.
    TYPES to_material_document_item TYPE tt_stock_item.
    TYPES: END OF ty_s_deep_create.
*
*
    METHODS: stocktransfer
      IMPORTING ls_stock_data     TYPE YMATERIAL_DOCUMENT_SCOM=>tys_a_material_document_head_2
                lt_stock_item_data TYPE tt_stock_item
      EXPORTING lv_error TYPE string
      RETURNING VALUE(result)     TYPE ty_s_deep_create
      RAISING   cx_static_check.


    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_MATERIAL_DOCUMENT_REST'.

ENDCLASS.



CLASS ZCL_STOCK_TRANSFER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
  ENDMETHOD.


  METHOD stocktransfer.

    DATA:
      ls_business_data TYPE ty_s_deep_create,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create,
      ls_deep_data     TYPE ty_s_deep_create.

    TRY.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                            comm_scenario  = comm_scenario
                                                            service_id     = service_id
               ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'YMATERIAL_DOCUMENT_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.
        DATA it_stock_property TYPE TABLE OF string.
        DATA it_stock_item_property TYPE TABLE OF string.

*        DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
*        TRY.
*            DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
*          CATCH cx_abap_context_info_error.
*            "handle exception
*        ENDTRY.
*        GET TIME STAMP FIELD DATA(systime).
*        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
************* STOCK TRANSFER HEADER DATA ********************
**        ls_stock_data-material_document_year = '2024'.
**        ls_stock_data-inventory_transaction_type = 'WA'.
*        ls_stock_data-document_date = CONV datn( sys_date ).
*        ls_stock_data-posting_date = CONV datn( sys_date ).
**        ls_stock_data-creation_date = CONV datn( sys_date ).
*        ls_stock_data-goods_movement_code = '03'.
*        ls_stock_data-reference_document = 'ADM123'.
*
*
*        ls_stock_item_data-plant = 'KL01'.
*        ls_stock_item_data-storage_location = 'KLIP'.
*        ls_stock_item_data-material = '93'.
*        ls_stock_item_data-goods_movement_type = '201'.
*        ls_stock_item_data-quantity_in_entry_unit = '1'.
*        ls_stock_item_data-batch = 'CA100'.
*        ls_stock_item_data-entry_unit = 'EA'.
**        ls_stock_item_data-issuing_or_receiving_plant = 'KL01'.
**        ls_stock_item_data-issuing_or_receiving_stora = 'KLIP'.
**        ls_stock_item_data-issg_or_rcvg_material = '37'.
**        ls_stock_item_data-issg_or_rcvg_batch = 'BD100'.
*        ls_stock_item_data-cost_center = '2010100000'.


*        APPEND ls_stock_item_data TO lt_stock_item_data.
*        CLEAR: ls_stock_item_data.

        it_stock_property = VALUE #(
*                                    ( |MATERIAL_DOCUMENT_YEAR| )
*                                    ( |INVENTORY_TRANSACTION_TYPE| )
                                    ( |DOCUMENT_DATE| )
                                    ( |POSTING_DATE| )
*                                    ( |CREATION_DATE| )
                                    ( |GOODS_MOVEMENT_CODE| )
                                    ( |REFERENCE_DOCUMENT| )

                                     ).
        it_stock_item_property = VALUE #(
                                            ( |PLANT| )
                                            ( |STORAGE_LOCATION| )
                                            ( |MATERIAL| )
                                            ( |GOODS_MOVEMENT_TYPE| )
                                            ( |QUANTITY_IN_ENTRY_UNIT| )
                                            ( |BATCH| )
                                            ( |ENTRY_UNIT| )
*                                            ( |ISSUING_OR_RECEIVING_PLANT| )
*                                            ( |ISSUING_OR_RECEIVING_STORA| )
*                                            ( |ISSG_OR_RCVG_MATERIAL| )
*                                            ( |ISSG_OR_RCVG_BATCH| )
                                            ( |COST_CENTER| )


                                         ).

        MOVE-CORRESPONDING ls_stock_data TO ls_deep_data.
        ls_deep_data-to_material_document_item = lt_stock_item_data.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_MATERIAL_DOCUMENT_HEADER' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_stock_property  ).
        lo_data_description_node->add_child( 'TO_MATERIAL_DOCUMENT_ITEM' )->set_properties( it_stock_item_property ).
        lo_request->set_deep_business_data(
        is_business_data    = ls_deep_data
        io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.



      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
      lv_error = lx_remote->get_longtext(  ).
        " Handle remote Exception
        " It contains details about the problems of your http(s) connection


      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
       lv_error = lx_gateway->get_longtext(  ).
        " Handle Exception

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
       lv_error = lx_web_http_client_error->get_longtext(  ).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.

      CATCH cx_http_dest_provider_error.
        "handle exception
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
