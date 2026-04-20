CLASS zcl_delivery_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .

    TYPES: tt_deli_item TYPE STANDARD TABLE OF YPHARMACY_BILL_SCOM=>tys_a_outb_delivery_item_type WITH NON-UNIQUE
                        DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE YPHARMACY_BILL_SCOM=>tys_a_outb_delivery_header_typ.
    TYPES to_delivery_document_item TYPE tt_deli_item.
    TYPES: END OF ty_s_deep_create.


    METHODS: deliverycreate
      IMPORTING ls_deli_data      TYPE YPHARMACY_BILL_SCOM=>tys_a_outb_delivery_header_typ
                lt_deli_item_data TYPE tt_deli_item
      EXPORTING lv_error TYPE string
      RETURNING VALUE(result)     TYPE ty_s_deep_create
      RAISING   cx_static_check.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_DELIVERY_REST'.

**********************************************************************
    DATA etags TYPE string.

    DATA: ls_pgi TYPE YPHARMACY_BILL_SCOM=>tys_parameters_6.
    TYPES: BEGIN OF ty_s_pick_deep,
             delivery_document TYPE YPHARMACY_BILL_SCOM=>tys_parameters_6,
             level             TYPE i.
    TYPES:       END OF ty_s_pick_deep.

ENDCLASS.



CLASS ZCL_DELIVERY_API IMPLEMENTATION.


  METHOD deliverycreate.
    DATA: ls_business_data TYPE ty_s_deep_create,
          ls_deep_data     TYPE ty_s_deep_create,
          lo_http_client   TYPE REF TO if_web_http_client,
          lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
          lo_request       TYPE REF TO /iwbep/if_cp_request_create,
          lo_response      TYPE REF TO /iwbep/if_cp_response_create.
    TRY.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                            comm_scenario  = comm_scenario
                                                            service_id     = service_id
               ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'YPHARMACY_BILL_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.
        DATA it_deli_property TYPE TABLE OF string.
        DATA it_deli_item_property TYPE TABLE OF string.

        it_deli_property = VALUE #(
                                    ( |ORDER_ID| )
                                    ( |SHIPPING_POINT| )
*                                    ( |ACTUAL_GOODS_MOVEMENT_DATE| )
*                                    ( |DELIVERY_DATE| )
                                    ( |BILL_OF_LADING| )
                                    ( |DELIVERY_PRIORITY| )


                                  ).

        it_deli_item_property = VALUE #(

                                           ( |REFERENCE_SDDOCUMENT| )


                                         ).

        MOVE-CORRESPONDING ls_deli_data TO ls_deep_data.
        ls_deep_data-to_delivery_document_item = lt_deli_item_data.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_OUTB_DELIVERY_HEADER' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_deli_property  ).
        lo_data_description_node->add_child( 'TO_DELIVERY_DOCUMENT_ITEM' )->set_properties( it_deli_item_property ).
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


    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    DATA: ls_business_data TYPE ty_s_deep_create,
          ls_deep_data     TYPE ty_s_deep_create,
          lo_http_client   TYPE REF TO if_web_http_client,
          lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
          lo_request       TYPE REF TO /iwbep/if_cp_request_create,
          lo_response      TYPE REF TO /iwbep/if_cp_response_create.

    DATA: ls_deli_data      TYPE YPHARMACY_BILL_SCOM=>tys_a_outb_delivery_header_typ.
    DATA: lt_deli_item_data TYPE TABLE OF YPHARMACY_BILL_SCOM=>tys_a_outb_delivery_item_type WITH NON-UNIQUE
                            DEFAULT KEY.
    DATA: ls_deli_item_data TYPE YPHARMACY_BILL_SCOM=>tys_a_outb_delivery_item_type.
    DATA: result TYPE ty_s_deep_create.
    etags =  cl_abap_context_info=>get_system_date( ) .
    TRY.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                            comm_scenario  = comm_scenario
                                                            service_id     = service_id
               ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'YPHARMACY_BILL_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.
        DATA it_deli_property TYPE TABLE OF string.
        DATA it_deli_item_property TYPE TABLE OF string.

*        ls_deli_data-shipping_point = 'KL01'.
*        ls_deli_data-etag = etags.

*        ls_deli_item_data-reference_sddocument = '46'.
        ls_deli_item_data-reference_sddocument = '0080000079'.
*        ls_deli_item_data-storage_location = 'KLGS'.
*        ls_deli_item_data-etag = etags.
        APPEND ls_deli_item_data TO lt_deli_item_data.
        CLEAR: ls_deli_item_data.


*    MODIFY ENTITIES OF I_BillingDocumentTP
*               ENTITY BillingDocument
*               EXECUTE CreateFromSDDocument AUTO FILL CID
*               WITH VALUE #(
*                   ( %param = VALUE #( _reference = VALUE #( (
**                     SDDocument = '0080010877'
**                     %control   = VALUE #( SDDocument = if_abap_behv=>mk-on
**                      ) )
*                    SDDocument = '0080000078'
*                     %control   = VALUE #( SDDocument = if_abap_behv=>mk-on ) ) )
*                                                 %control   = VALUE #( _reference = if_abap_behv=>mk-on ) ) ) )
*
*               RESULT DATA(lt_result_modify)
*               FAILED DATA(ls_failed_modify)
*               REPORTED DATA(ls_reported_modify).


        MODIFY ENTITIES OF i_billingdocumenttp
                   ENTITY billingdocument
                   EXECUTE createfromsddocument AUTO FILL CID
                   WITH VALUE #(
                   ( %param = VALUE #( _reference = VALUE #( (
                     sddocument = '0080000085'
*                 %control   = VALUE #( SDDocument = if_abap_behv=>mk-on ) )
*               ( SDDocument = lv_sales_order
                     %control   = VALUE #( sddocument = if_abap_behv=>mk-on ) ) )
                                %control   = VALUE #( _reference = if_abap_behv=>mk-on ) )

                                               ) )
                   RESULT DATA(lt_result_modify)
                   FAILED DATA(ls_failed_modify)
                   REPORTED DATA(ls_reported_modify).
        COMMIT ENTITIES BEGIN
                   RESPONSE OF i_billingdocumenttp
                   FAILED   DATA(ls_failed_commit)
                   REPORTED DATA(ls_reported_commit).

*        CONVERT KEY OF i_billingdocumenttp FROM lt_result_modify[ 1 ]-%param-%pid TO DATA(ls_billingdocument).

        COMMIT ENTITIES END.


        it_deli_property = VALUE #(
                                    ( |ORDER_ID| )
                                    ( |SHIPPING_POINT| )
*                                    ( |ACTUAL_GOODS_MOVEMENT_DATE| )
*                                    ( |DELIVERY_DATE| )
                                    ( |BILL_OF_LADING| )
                                    ( |DELIVERY_PRIORITY| )



                                  ).

        it_deli_item_property = VALUE #(

                                           ( |REFERENCE_SDDOCUMENT| )


                                         ).

        MOVE-CORRESPONDING ls_deli_data TO ls_deep_data.
        ls_deep_data-to_delivery_document_item = lt_deli_item_data.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_OUTB_DELIVERY_HEADER' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_deli_property  ).
        lo_data_description_node->add_child( 'TO_DELIVERY_DOCUMENT_ITEM' )->set_properties( it_deli_item_property ).
        lo_request->set_deep_business_data(
        is_business_data    = ls_deep_data
        io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.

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
