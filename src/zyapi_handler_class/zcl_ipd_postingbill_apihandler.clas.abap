CLASS zcl_ipd_postingbill_apihandler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.
    TYPES: tt_ipd_pbill TYPE STANDARD TABLE OF yipd_posting_bill=>tys_zhims_c_ipd_postingbill__4 WITH NON-UNIQUE DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE yipd_posting_bill=>tys_zhims_c_ipd_postingbill__5 AS parent.
    TYPES   bill_head TYPE tt_ipd_pbill.
    TYPES: END OF ty_s_deep_create.

    METHODS ipdbillheadcreate
      IMPORTING ls_pbill      TYPE yipd_posting_bill=>tys_zhims_c_ipd_postingbill__5
                lt_pbillhead  TYPE tt_ipd_pbill
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_POSTINGBILL_REST'.

ENDCLASS.



CLASS ZCL_IPD_POSTINGBILL_APIHANDLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA: ls_pbill     TYPE yipd_posting_bill=>tys_zhims_c_ipd_postingbill__5,
          lt_pbillhead TYPE STANDARD TABLE OF yipd_posting_bill=>tys_zhims_c_ipd_postingbill__4,
          ls_pbillhead TYPE yipd_posting_bill=>tys_zhims_c_ipd_postingbill__4.

    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE patient_id = '1000000005'
    AND ipd_bill = 'IP5000004'
    INTO @DATA(ls_bill).

    MOVE-CORRESPONDING ls_bill TO ls_pbillhead.
    ls_pbill-patient_id = ls_bill-patient_id.
    ls_pbill-adm_id = ls_bill-adm_id.
    ls_pbill-ipd_bill = ls_bill-ipd_bill.
    ls_pbillhead-bill_head = 'BED CHARGES'.
    ls_pbillhead-bill_subhead = 'BED'.
    ls_pbillhead-ipd_pack = 'CALPOL'.
    ls_pbillhead-amount = 10000.
    ls_pbillhead-itm_no = '1'.
    ls_pbillhead-is_active_entity = abap_true.
*    ls_pbillhead-has_active_entity = abap_true.
*    ls_pbillhead-has_draft_entity = abap_true.
    lt_pbillhead = VALUE #( (  ls_pbillhead ) ).

    TRY.
        DATA(result) = ipdbillheadcreate( ls_pbill = ls_pbill
                                     lt_pbillhead = lt_pbillhead   ).
      CATCH cx_static_check.

    ENDTRY.

  ENDMETHOD.


  METHOD ipdbillheadcreate.

    DATA:
      ls_business_data TYPE ty_s_deep_create,
      ls_deep_data     TYPE ty_s_deep_create,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create.


    TRY.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                     comm_scenario  = comm_scenario
                                                     service_id     = service_id ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v4_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'YIPD_POSTING_BILL'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.

        DATA it_hdr_property TYPE TABLE OF string.
        DATA it_billhead_property TYPE TABLE OF string.

        it_hdr_property = VALUE #(
                                        ( |PATIENT_ID| )
*                                        ( |IPD_BILL| )
*
                                        ( |ADM_ID| )
                                        ( |ZDATE| )
                                        ( |ZTIME| )
                                        ( |GROSS_AMOUNT| )
                                        ( |BEFR_GROSS_AMOUNT| )
                                        ( |PACKAGE_AMOUNT| )
                                        ( |EXCESS_AMOUNT| )
                                        ( |SERVICE_CHARGE| )
                                        ( |DISC_PER| )
                                        ( |ZDISC_AMT| )
                                        ( |ZNET_AMT| )
                                        ( |AMOUNT| )
                                        ( |AFTERD_NET_AMOUNT| )
                                        ( |ANNEX_GROSS_AMOUNT| )
                                        ( |ANNEX_SERVICE_CHARGE| )
                                        ( |ANNEX_ZNET_AMT| )
                                        ( |INADD_ITEMS| )
                                        ( |NON_SEC_AMT| )
                                        ( |CO_PAYMENT_AMT| )
                                        ( |APPROVED| )
                                        ( |GSTIN_NO| )
                                        ( |CUKY| )
                                        ( |ZCREATEDBY| )
                                        ( |ZCHNGDBY| )

                                        ( |HAS_DRAFT_ENTITY| )
                                        ( |HAS_ACTIVE_ENTITY| )
                                        ( |IS_ACTIVE_ENTITY| )
                                     ).
        it_billhead_property = VALUE #(
                                ( |PATIENT_ID| )
*                                ( |IPD_BILL| )
*                                ( |ITM_NO| )
                                ( |IPD_PACK| )
                                ( |BILL_HEAD| )
                                ( |BILL_SUBHEAD| )
                                ( |AMOUNT| )
                                ( |PACKAGE_LIMIT| )
                                ( |LIMIT| )
                                ( |DISCOUNT_PER| )
                                ( |DISCOUNT_RS| )
                                ( |NET_AMOUNT| )
                                ( |CUKY| )
                                ( |SERVICE_CHARGE| )
                                ( |ZCREATEDBY| )
                                ( |ZCHNGDBY| )

                                ( |HAS_DRAFT_ENTITY| )
                                ( |HAS_ACTIVE_ENTITY| )
                                ( |IS_ACTIVE_ENTITY| )
                             ).


        MOVE-CORRESPONDING ls_pbill TO ls_deep_data.
        ls_deep_data-bill_head = lt_pbillhead.
        ls_deep_data-is_active_entity = abap_true.
        ls_deep_data-has_active_entity = abap_true.
*        ls_deep_data-has_draft_entity = abap_true.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_IPD_POSTINGBILL__3' )->create_request_for_create( ).

        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_hdr_property  ).
        lo_data_description_node->add_child( 'BILL_HEAD' )->set_properties( it_billhead_property ).
        lo_request->set_deep_business_data(
                is_business_data    = ls_deep_data
                io_data_description = lo_data_description_node ).

        lo_response = lo_request->execute( ).
        lo_request->check_execution( ).
        lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).
        result = ls_business_data.

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).

      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
