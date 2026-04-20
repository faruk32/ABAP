CLASS zcl_credit_memo_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES : if_oo_adt_classrun.

    TYPES: tt_item_deep_create TYPE STANDARD TABLE OF zopd_refund_scom_new=>tys_a_credit_memo_request_it_2 WITH NON-UNIQUE
         DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zopd_refund_scom_new=>tys_a_credit_memo_request_type AS cred.
    TYPES   to_item TYPE tt_item_deep_create.

    TYPES: END OF ty_s_deep_create.

    METHODS: create_creditmemo
      IMPORTING
                ls_header     TYPE zopd_refund_scom_new=>tys_a_credit_memo_request_type
                lt_item       TYPE tt_item_deep_create
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_CREDIT_MEMO_REST'.
ENDCLASS.



CLASS ZCL_CREDIT_MEMO_API_HANDLER IMPLEMENTATION.


  METHOD create_creditmemo.
    DATA:
      ls_business_data TYPE ty_s_deep_create,
*      lt_soi_data      TYPE tt_item_deep_create,
*      lt_pric_data     TYPE tt_prc_deep_create,
      ls_deep_data     TYPE ty_s_deep_create,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create.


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
                                                 proxy_model_id      = 'zopd_refund_scom_new'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.
        DATA it_credit_property TYPE TABLE OF string.
        DATA it_item_property TYPE TABLE OF string.
        DATA it_pricing_property TYPE TABLE OF string.
        DATA: ls_credit_data TYPE zopd_refund_scom_new=>tys_a_credit_memo_request_type.

        it_credit_property = VALUE #(
                                ( |CREDIT_MEMO_REQUEST_TYPE|    )
                                ( |REFERENCE_SDDOCUMENT|    )
                                ( |SDDOCUMENT_REASON|    )

                                                ).
        it_item_property = VALUE #(
                         ( |REFERENCE_SDDOCUMENT|    )
                         ( |REFERENCE_SDDOCUMENT_ITEM|  )
                         ( |REQUESTED_QUANTITY| )

                                         ).
* Prepare business data

        MOVE-CORRESPONDING ls_header TO ls_deep_data.
        ls_deep_data-to_item = lt_item.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CREDIT_MEMO_REQUEST' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_credit_property  ).
        lo_data_description_node->add_child( 'TO_ITEM' )->set_properties( it_item_property ).
        lo_request->set_deep_business_data(
                is_business_data    = ls_deep_data
                io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.
      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).

      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.


* Prepare business data
    DATA(ls_credit_data) = VALUE zopd_refund_scom_new=>tys_a_credit_memo_request_type(
              credit_memo_request_type = 'CR'
              reference_sddocument        = '90000005'
              SDDocument_Reason        = '001'
              ).

    DATA(lt_soi_data) = VALUE tt_item_deep_create(
                        (  reference_sddocument = '90000005'
                         reference_sddocument_item = '30'
                         requested_quantity = '1' )
    ).


    TRY.
        DATA(ls_result) = create_creditmemo(
            ls_header = ls_credit_data
            lt_item   = lt_soi_data ).
            out->write( ls_result-credit_memo_request ).
      CATCH cx_static_check INTO DATA(lx_error).
        out->write( lx_error->get_longtext(  ) ).
        "handle exception
    ENDTRY.


  ENDMETHOD.
ENDCLASS.
