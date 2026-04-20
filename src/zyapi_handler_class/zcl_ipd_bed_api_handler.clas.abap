CLASS zcl_ipd_bed_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: tt_ipd_bed_item TYPE STANDARD TABLE OF zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype WITH NON-UNIQUE DEFAULT KEY.
    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zipd_bed_id=>tys_zhims_c_ipd_bedtype AS parent.
    TYPES   child TYPE tt_ipd_bed_item.
    TYPES: END OF ty_s_deep_create.

    METHODS: ipdbedcreate
      IMPORTING ls_bed        TYPE zipd_bed_id=>tys_zhims_c_ipd_bedtype

      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.

    METHODS: ipdbeditemupdate
      IMPORTING ls_bed_item   TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype
*      ls_bed        TYPE zipd_bed_id=>tys_zhims_c_ipd_bedtype
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.

    METHODS: ipdbeditemcreate
      IMPORTING ls_bed        TYPE zipd_bed_id=>tys_zhims_c_ipd_bedtype
                ls_bed_item   TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype
      RETURNING VALUE(result) TYPE ty_s_deep_create
      RAISING   cx_static_check.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_IPD_BED_V4_REST'.
ENDCLASS.



CLASS ZCL_IPD_BED_API_HANDLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_bed_item TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype,
          ls_bed      TYPE zipd_bed_id=>tys_zhims_c_ipd_bedtype.
    SELECT SINGLE * FROM zipd_bed_item
     WHERE adm_id =  'IPA4000008' INTO  @DATA(ls_temp) .
    ls_bed_item-patient_id = ls_temp-patient_id.
    ls_bed_item-adm_id = 'IPA4000009'.
*    ls_bed_item-sl_no = ls_temp-sl_no + 1.
    ls_bed_item-todt = '20241130' .
    ls_bed_item-has_active_entity = abap_true.
    ls_bed_item-is_active_entity = abap_true.
    ls_bed_item-has_draft_entity = abap_true.

    ls_bed-patient_id = ls_temp-patient_id.
    ls_bed-adm_id = 'IPA4000009'.
    ls_bed-has_active_entity = abap_true.
    ls_bed-is_active_entity = abap_true.
    ls_bed-has_draft_entity = abap_false.
*    ls_bed-p = ls_temp-changablebedid.
*    ls_bed-bed_type = ls_temp-chgbl_bed_typ.
*    ls_bed-eff_date = ls_temp-eff_date.
*    ls_bed-eff_time = ls_temp-eff_time.
*
    TRY.
        DATA(result) = ipdbeditemcreate( ls_bed = ls_bed
                                         ls_bed_item = ls_bed_item ).
      CATCH cx_static_check.
        "handle exception
    ENDTRY.

  ENDMETHOD.


  METHOD ipdbedcreate.
    DATA:
      ls_given_data    TYPE zipd_bed_id=>tys_zhims_c_ipd_bedtype,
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
                                                 proxy_model_id      = 'ZIPD_BED_ID'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.



** Prepare business data
        ls_given_data = VALUE #(
                  patient_id                  = ls_bed-patient_id
                  adm_id                      = ls_bed-adm_id
                  bed_id                      = ls_bed-bed_id
                  bed_type                    = ls_bed-bed_type
                  eff_date                    = ls_bed-eff_date
                  eff_time                    = ls_bed-eff_time
                  has_draft_entity            = abap_true
*          draft_entity_creation_date  = 20170101123000
*          draft_entity_last_change_d  = 20170101123000
                  has_active_entity           = abap_true
                  is_active_entity            = abap_true ).


        lo_request = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_IPD_BED' )->create_request_for_create( ).
        lo_request->set_business_data( ls_given_data ).
        lo_response = lo_request->execute( ).
        lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).
        result = ls_business_data.
        DATA(bed) = result-bed_id.
      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(gettext) = lx_remote->get_longtext(  ).



      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).


      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).

        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.


  METHOD ipdbeditemcreate.

    DATA:
      ls_deep_data     TYPE ty_s_deep_create,
      ls_business_data TYPE ty_s_deep_create,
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
                                                 proxy_model_id      = 'ZIPD_BED_ID'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.


        DATA it_bed_property TYPE TABLE OF string.
        DATA it_item_property TYPE TABLE OF string.

        it_bed_property = VALUE #(
                                        ( |PATIENT_ID| )
                                        ( |ADM_ID| )
                                        ( |BED_ID| )
                                        ( |BED_TYPE| )
                                        ( |EFF_DATE| )
                                        ( |EFF_TIME| )
                                        ( |HAS_DRAFT_ENTITY| )
                                        ( |HAS_ACTIVE_ENTITY| )
                                        ( |IS_ACTIVE_ENTITY| )
                                     ).
        it_item_property = VALUE #(
                                ( |PATIENT_ID| )
*                                ( |SLNO| )
                                ( |ADM_ID| )
                                ( |HAS_DRAFT_ENTITY| )
                                ( |HAS_ACTIVE_ENTITY| )
                                ( |IS_ACTIVE_ENTITY| )
                             ).
        DATA lt_bed_item LIKE TABLE OF ls_bed_item.
        APPEND ls_bed_item TO lt_bed_item.
*        APPEND VALUE #(  ls_bed_item  ) TO data(lt_bed_item).
        MOVE-CORRESPONDING ls_bed TO ls_deep_data.
        ls_deep_data-child = lt_bed_item.
*
*
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_IPD_BED' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
lo_data_description_node->set_properties( it_bed_property  ).
        lo_data_description_node->add_child( 'CHILD' )->set_properties( it_item_property ).
        lo_request->set_deep_business_data(
                is_business_data    = ls_deep_data
                io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).



         lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.
*        result = it_item_property.
      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(gettext) = lx_remote->get_longtext(  ).

      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
            DATA(lxgateway) = lx_gateway->get_longtext(  ).
      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.


  METHOD ipdbeditemupdate.

    DATA:
      ls_business_data TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype,
      ls_entity_key    TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_resource      TYPE REF TO /iwbep/if_cp_resource_entity,
      lo_request       TYPE REF TO /iwbep/if_cp_request_update,
      lo_response      TYPE REF TO /iwbep/if_cp_response_update.



    TRY.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                        comm_scenario  = comm_scenario
                                                service_id     = service_id ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v4_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZIPD_BED_ID'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.


        " Set entity key
        ls_entity_key = VALUE #(
                  patient_id        = ls_bed_item-patient_id
                  adm_id            = ls_bed_item-adm_id
                  sl_no             = ls_bed_item-sl_no
                  is_active_entity  = abap_true ).

        " Prepare the business data
        ls_business_data = VALUE #(
                 patient_id                   = ls_bed_item-patient_id
                  adm_id                      = ls_bed_item-adm_id
                  sl_no                       = ls_bed_item-sl_no
                  presentbedid                = ls_bed_item-presentbedid
                  presentbed                  = ls_bed_item-presentbed
                  changablebedid              = ls_bed_item-changablebedid
                  changablebed                = ls_bed_item-changablebed
                  fromdt                      = ls_bed_item-fromdt
                  todt                        = ls_bed_item-todt
*noofdays                    = 'Noofdays'
*cuky_field                  = 'CukyField'
*rate                        = 5550
                  zcreatedby                  = ls_bed_item-zcreatedby
                  zcreatedat                  = ls_bed_item-zcreatedat
                  zchngdby                    = ls_bed_item-zcreatedby
                  zlcllastchanged             = ls_bed_item-zlcllastchanged
                  zlastchanged                = ls_bed_item-zlastchanged
                  has_draft_entity            = abap_true
*          draft_entity_creation_date  = 20170101123000
*          draft_entity_last_change_d  = 20170101123000
                  has_active_entity           = abap_true
                  is_active_entity            = abap_true ).


        lo_resource = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_IPD_BED_ITEM' )->navigate_with_key( ls_entity_key ).
        lo_request = lo_resource->create_request_for_update( /iwbep/if_cp_request_update=>gcs_update_semantic-put ).



        lo_request->set_business_data( ls_business_data ).


        lo_response = lo_request->execute( ).

        " Get updated entity
        CLEAR ls_business_data.
        lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(gettext) = lx_remote->get_longtext(  ).
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).


      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).

        RAISE SHORTDUMP lx_web_http_client_error.


    ENDTRY.
  ENDMETHOD.
ENDCLASS.
