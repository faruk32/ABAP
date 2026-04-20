CLASS zcl_slots_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: tt_slots TYPE STANDARD TABLE OF YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctb_slotstype WITH NON-UNIQUE
       DEFAULT KEY.
    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctbtype AS parent.
    TYPES   child TYPE tt_slots.
    TYPES: END OF ty_s_deep_create.
    METHODS: doctorslotcreate
      IMPORTING ls_doctor     TYPE YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctbtype
                lt_slots      TYPE tt_slots
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.
    METHODS: doctorslotupdate
      IMPORTING
                ls_slots      TYPE LINE OF tt_slots
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.
    METHODS: doctorheaderdelete
      IMPORTING ls_doctor     TYPE YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctbtype
*                lt_slots      TYPE tt_slots
*      IMPORTING ls_slots      TYPE YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctbtype
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_SLOTS_V4_REST'.
ENDCLASS.



CLASS ZCL_SLOTS_API_HANDLER IMPLEMENTATION.


  METHOD doctorheaderdelete.


    DATA:
      ls_entity_key    TYPE yctb_scom_api_v4=>tys_zhims_c_opd_ctbtype,
      ls_business_data TYPE yctb_scom_api_v4=>tys_zhims_c_opd_ctbtype,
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
                                                 proxy_model_id      = 'YCTB_SCOM_API_V4'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.


        "Set entity key
        ls_entity_key = VALUE #(
                  doctorid          = ls_doctor-doctorid
                  zbookdate          = ls_doctor-zbookdate

                  is_active_entity  = abap_true ).

        "Navigate to the resource and create a request for the delete operation
        lo_resource = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_OPD_CTB' )->navigate_with_key( ls_entity_key ).
        lo_request = lo_resource->create_request_for_delete( ).

        " ETag is needed
        " You need to retrieve it and then set it here
*lo_request->set_if_match( ls_business_data-etag ).

        " Execute the request
        lo_request->execute( ).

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


  METHOD doctorslotcreate.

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
                                                 proxy_model_id      = 'YCTB_SCOM_API_V4'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.

        DATA it_doctor_property TYPE TABLE OF string.
        DATA it_slot_property TYPE TABLE OF string.

        it_doctor_property = VALUE #(
                                        ( |DOCTORID| )
                                        ( |DOCNAME| )
                                        ( |SPEC| )
                                        ( |ZBOOKDATE| )
                                        ( |LOCATION| )
                                        ( |HAS_DRAFT_ENTITY| )
                                        ( |HAS_ACTIVE_ENTITY| )
                                        ( |IS_ACTIVE_ENTITY| )
                                     ).
        it_slot_property = VALUE #(
                                ( |DOCTORID| )
*                                ( |SLNO| )
                                ( |SLOT| )
                                ( |LOCATION| )
                                ( |BOOKDATE| )
                                ( |TELEBOOKINGID| )
                                ( |HAS_DRAFT_ENTITY| )
                                ( |HAS_ACTIVE_ENTITY| )
                                ( |IS_ACTIVE_ENTITY| )
                             ).

        MOVE-CORRESPONDING ls_doctor TO ls_deep_data.
        ls_deep_data-child = lt_slots.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_OPD_CTB' )->create_request_for_create( ).
        " Navigate to the resource and create a request for the create operation
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_doctor_property  ).
        lo_data_description_node->add_child( 'CHILD' )->set_properties( it_slot_property ).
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


  METHOD doctorslotupdate.

    DATA:
      ls_business_data TYPE YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctb_slotstype,
      ls_entity_key    TYPE YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctb_slotstype,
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
                                                 proxy_model_id      = 'YCTB_SCOM_API_V4'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.



        ls_entity_key = VALUE #(
                  doctorid          = ls_slots-doctorid
                  slno              = ls_slots-slno
                  bookdate          = ls_slots-bookdate
                  slot              = ls_slots-slot
                  is_active_entity  = abap_true ).

        " Prepare the business data
        ls_business_data = VALUE #(
                  doctorid                    = ls_slots-doctorid
                  slno                        = ls_slots-slno
                  bookdate                    = ls_slots-bookdate
                  slot                        = ls_slots-slot
                  telebookingid               = ls_slots-telebookingid
                  patient                     = ls_slots-patient
                  patientid                   = ls_slots-patientid
                  gender                      = ls_slots-gender
                  mob                         = ls_slots-mob
                  has_draft_entity            = abap_true
*                  draft_entity_creation_date  = 20170101123000
*                  draft_entity_last_change_d  = 20170101123000
                  has_active_entity           = abap_true
                  is_active_entity            = abap_true ).

        lo_resource = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_OPD_CTB_SLOTS' )->navigate_with_key( ls_entity_key ).
        lo_request = lo_resource->create_request_for_update( /iwbep/if_cp_request_update=>gcs_update_semantic-put ).

        lo_request->set_business_data( ls_business_data ).

        lo_response = lo_request->execute( ).

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).

      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).

        RAISE SHORTDUMP lx_web_http_client_error.


    ENDTRY.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_doctor TYPE YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctbtype,
          lt_slots  TYPE STANDARD TABLE OF YCTB_SCOM_API_V4=>tys_zhims_c_opd_ctb_slotstype.
    SELECT SINGLE * FROM zopd_doc_sche_i INTO @DATA(ls_temp).
    SELECT SINGLE * FROM zopd_doc_sche WHERE docname = @ls_temp-docname INTO @DATA(ls_temp_h) .

    ls_doctor-doctorid = ls_temp_h-docid.
    ls_doctor-zbookdate = ls_temp-selectday.
    ls_doctor-docname = ls_temp-docname.
    lt_slots[ 1 ]-doctorid = ls_temp_h-docid.
    lt_slots[ 1 ]-bookdate = ls_temp-selectday.
    lt_slots[ 1 ]-slot = '1:00 to 2:00'.



*    TRY.
*        DATA(result) = doctorslotcreate( ls_doctor = ls_doctor
*                                         lt_slots = lt_slots ).
*      CATCH cx_static_check.
*        "handle exception
*    ENDTRY.
  ENDMETHOD.
ENDCLASS.
