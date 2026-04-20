CLASS zcl_billhead_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.


    INTERFACES if_oo_adt_classrun.
    TYPES: tt_billhead TYPE STANDARD TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp WITH NON-UNIQUE
       DEFAULT KEY.
    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype AS bill_hdr.
    TYPES   zbill_head TYPE tt_billhead.
    TYPES: END OF ty_s_deep_create.
    METHODS: BillheadCreate
      IMPORTING ls_bill_hdr   TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype
                lt_bill_head  TYPE tt_billhead
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.
    METHODS: BillheadUpdate
      IMPORTING ls_bill_head  TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp
      RETURNING VALUE(result) TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp
      RAISING   cx_static_check.
    METHODS: BillheadDelete
      IMPORTING ls_bill_head  TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp
      RETURNING VALUE(result) TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp
      RAISING   cx_static_check.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_PBILL_REST'.
ENDCLASS.



CLASS ZCL_BILLHEAD_API_HANDLER IMPLEMENTATION.


  METHOD billheadcreate.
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
                                                 proxy_model_id      = 'ZPBILL_SCOM_API_V4'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.

        DATA it_hdr_property TYPE TABLE OF string.
        DATA it_bill_property TYPE TABLE OF string.
        it_hdr_property = VALUE #(
                                       ( |PATIENT_ID| )
                                       ( |ADM_ID| )
*                                   ( |EITHER| )
*                                   ( |ZDATE| )
                                       ( |CUKY| )
                                       ( |HAS_DRAFT_ENTITY| )
                                       ( |HAS_ACTIVE_ENTITY| )
                                       ( |IS_ACTIVE_ENTITY| )
                                         ).
        it_bill_property = VALUE #(
                                       ( |PATIENT_ID| )
*                                   ( |ITM_NO| )
                                       ( |IPD_PACK| )
                                       ( |BILL_HEAD| )
                                       ( |BILL_SUBHEAD| )
*                                   ( |AMOUNT| )
*                                   ( |PACKAGE_LIMIT| )
*                                   ( |LIMIT| )
*                                   ( |DISCOUNT_PER| )
*                                   ( |DISCOUNT_RS| )
*                                   ( |NET_AMOUNT| )
*                                   ( |CUKY| )
*                                   ( |SERVICE_CHARGE| )
*                                   ( |ZCREATEDBY| )
                                       ( |HAS_DRAFT_ENTITY| )
                                       ( |HAS_ACTIVE_ENTITY| )
                                       ( |IS_ACTIVE_ENTITY| )
                                         ).
        MOVE-CORRESPONDING ls_bill_hdr TO ls_deep_data.
        ls_deep_data-zbill_head = lt_bill_head.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_ZIPD_FBILL_HDR' )->create_request_for_create( ).
        " Navigate to the resource and create a request for the create operation
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_hdr_property  ).
        lo_data_description_node->add_child( 'ZBILL_HEAD' )->set_properties( it_bill_property ).
        lo_request->set_deep_business_data(
                is_business_data    = ls_deep_data
                io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.
      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(gettext) = lx_remote->get_longtext(  ).
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        RAISE SHORTDUMP lx_web_http_client_error.
      CATCH cx_http_dest_provider_error.

    ENDTRY.

  ENDMETHOD.


  METHOD billheaddelete.

    DATA:
      ls_entity_key    TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
      ls_business_data TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_resource      TYPE REF TO /iwbep/if_cp_resource_entity,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_delete.


    TRY.
        " Create http client
        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                     comm_scenario  = comm_scenario
                                                     service_id     = service_id ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v4_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZPBILL_SCOM_API_V4'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.
        "Set entity key
        ls_entity_key = VALUE #(
                  patient_id        = ls_bill_head-patient_id
                  ipd_bill          = ls_bill_head-ipd_bill
                  itm_no            = ls_bill_head-itm_no
                  is_active_entity  = abap_true ).

        lo_resource = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_ZBILL_HEAD_ITEM' )->navigate_with_key( ls_entity_key ).
        lo_request = lo_resource->create_request_for_delete( ).

        lo_request->execute( ).

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(lx_remote_err) =  lx_remote->get_longtext( ).
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        DATA(lx_gateway_err) =  lx_gateway->get_longtext( ).
      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        DATA(lx_http_err) =  lx_web_http_client_error->get_longtext( ).
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.


  METHOD billheadupdate.

    DATA:
      ls_business_data TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
      ls_entity_key    TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_resource      TYPE REF TO /iwbep/if_cp_resource_entity,
      lo_request       TYPE REF TO /iwbep/if_cp_request_update,
      lo_response      TYPE REF TO /iwbep/if_cp_response_update.



    TRY.
        " Create http client
        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                     comm_scenario  = comm_scenario
                                                     service_id     = service_id ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v4_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZPBILL_SCOM_API_V4'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.
        " Set entity key
        ls_entity_key = VALUE #(
                  patient_id        = ls_bill_head-patient_id
                  ipd_bill          = ls_bill_head-ipd_bill
                  itm_no            = ls_bill_head-itm_no
                  is_active_entity  = abap_true
                   ).
        " Prepare the business data
        ls_business_data = VALUE #(
                  patient_id                  = ls_bill_head-patient_id
                  ipd_bill                    = ls_bill_head-ipd_bill
                  itm_no                      = ls_bill_head-itm_no
                  ipd_pack                    = ls_bill_head-ipd_pack
                  bill_head                   = ls_bill_head-bill_head
                  bill_subhead                = ls_bill_head-bill_subhead
                  amount                      = ls_bill_head-amount
                  package_limit               = ls_bill_head-package_limit
                  limit                       = ls_bill_head-limit
                  discount_per                = ls_bill_head-discount_per
                  discount_rs                 = ls_bill_head-discount_rs
                  net_amount                  = ls_bill_head-net_amount
                  cuky                        = ls_bill_head-cuky
                  service_charge              = ls_bill_head-service_charge
                  zcreatedby                  = ls_bill_head-zcreatedby
                  zchngdby                    = ls_bill_head-zchngdby
                  has_draft_entity            = abap_true
                  has_active_entity           = abap_true
                  is_active_entity            = abap_true ).

        " Navigate to the resource and create a request for the update operation
        lo_resource = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_ZBILL_HEAD_ITEM' )->navigate_with_key( ls_entity_key ).
        lo_request = lo_resource->create_request_for_update( /iwbep/if_cp_request_update=>gcs_update_semantic-put ).
        lo_request->set_business_data( ls_business_data ).
        " Execute the request and retrieve the business data
        lo_response = lo_request->execute( ).

        CLEAR ls_business_data.
        lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).
        result =  ls_business_data.
      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(lx_remote_err) =  lx_remote->get_longtext( ).
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        DATA(lx_gateway_err) =  lx_gateway->get_longtext( ).
      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        DATA(lx_http_err) =  lx_web_http_client_error->get_longtext( ).
        RAISE SHORTDUMP lx_web_http_client_error.
    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
          lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
          ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.
    .
    SELECT SINGLE * FROM zbill_head_item WHERE patient_id = '14081'
    INTO @DATA(ls_bill).
*    ls_bill_hdr-patient_id = ls_bill_head-patient_id.

    MOVE-CORRESPONDING ls_bill TO ls_bill_head.
*    ls_bill_head-bill_head = 'Investigations'.
*    ls_bill_head-bill_head = 'Investigations'.
    ls_bill_head-ipd_pack = 'CALPOL'.
    ls_bill_head-amount = 1200.
*    ls_bill_head-itm_no = '3'.
    CLEAR: ls_bill_head-bill_head, ls_bill_head-bill_subhead.

*    TRY.
*        DATA(result) = billheadupdate(
*                                    ls_bill_head = ls_bill_head
*
*                                    ).
*      CATCH cx_static_check.
*        "handle exception
*    ENDTRY.

  ENDMETHOD.
ENDCLASS.
