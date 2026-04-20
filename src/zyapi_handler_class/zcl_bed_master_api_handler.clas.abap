CLASS zcl_bed_master_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
   INTERFACES if_oo_adt_classrun.
   METHODS: BEDMASTERUPDATE
      IMPORTING ls_bed        TYPE YBED_MASTER_SCOMM=>tys_zhims_c_zbed_master_dtldty
      RETURNING VALUE(result) TYPE ty_cust_data
      RAISING   cx_static_check.
  PROTECTED SECTION.
  PRIVATE SECTION.
   CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_BED_MASTER_V4_REST'.
ENDCLASS.



CLASS ZCL_BED_MASTER_API_HANDLER IMPLEMENTATION.


  METHOD bedmasterupdate.

DATA:
  ls_business_data TYPE YBED_MASTER_SCOMM=>tys_zhims_c_zbed_master_dtldty,
  ls_entity_key    TYPE YBED_MASTER_SCOMM=>tys_zhims_c_zbed_master_dtldty,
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
                                         proxy_model_id      = 'YBED_MASTER_SCOMM'
                                         proxy_model_version = '0001' )
    io_http_client             = lo_http_client
    iv_relative_service_root   = ' ' ).

ASSERT lo_http_client IS BOUND.


" Set entity key
ls_entity_key = VALUE #(
          bedid             = ls_bed-bedid
          bed_type          = ls_bed-bed_type
          location          = ls_bed-location
          is_active_entity  = abap_true ).

" Prepare the business data
ls_business_data = VALUE #(
          bedid                       = ls_bed-bedid
          bed_type                    = ls_bed-bed_type
          location                    = ls_bed-location
          floor                       = ls_bed-floor
          ward_no                     = ls_bed-ward_no
          ward_desc                   = ls_bed-ward_desc
          availability                = ls_bed-availability
          zcreatedby                  = ls_bed-zcreatedby
          zcreatedat                  = ls_bed-zcreatedat
          zchngdby                    = ls_bed-zchngdby
          zlcllastchanged             = ls_bed-zlcllastchanged
          zlastchanged                = ls_bed-zlastchanged
          has_draft_entity            = abap_true
*          draft_entity_creation_date  =
*          draft_entity_last_change_d  = 20170101123000
          has_active_entity           = abap_true
          is_active_entity            = abap_true ).

" Navigate to the resource and create a request for the update operation
lo_resource = lo_client_proxy->create_resource_for_entity_set( 'ZHIMS_C_ZBED_MASTER_DTLD' )->navigate_with_key( ls_entity_key ).
lo_request = lo_resource->create_request_for_update( /iwbep/if_cp_request_update=>gcs_update_semantic-put ).

" ETag is needed
" You need to retrieve it and then set it here
*lo_request->set_if_match( ls_business_data-etag ).

lo_request->set_business_data( ls_business_data ).

" Execute the request and retrieve the business data
lo_response = lo_request->execute( ).

" Get updated entity
*CLEAR ls_business_data.
*lo_response->get_business_data( importing es_business_data = ls_business_data ).

CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
DATA(gettext) = lx_remote->get_longtext(  ).
" Handle remote Exception
" It contains details about the problems of your http(s) connection

CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
" Handle Exception

CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
" Handle Exception
RAISE SHORTDUMP lx_web_http_client_error.


ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
       SELECT FROM zvh_bed_availability FIELDS value_position, value_low  INTO TABLE @DATA(lt_availability).
    SORT: lt_availability BY value_position.
    DATA(lv_avl) = lt_availability[ 1 ]-value_low.
    DATA(lv_rele) = lt_availability[ 2 ]-value_low.
    DATA(lv_occu) = lt_availability[ 3 ]-value_low.
    DATA(lv_temp) = lt_availability[ 4 ]-value_low.
    DATA(lv_unavl) = lt_availability[ 5 ]-value_low.
    DATA: ls_bed    TYPE YBED_MASTER_SCOMM=>tys_zhims_c_zbed_master_dtldty.
          ls_bed-bedid = '1321'.
          ls_bed-bed_type = 'ICU 1'.
          ls_bed-location = 'KOLKATA'.
          ls_bed-availability = lv_avl.
*    TRY.
*        data(result) = bedmasterupdate( ls_bed = ls_bed ).
*      CATCH cx_static_check.
*        "handle exception
*    ENDTRY.




  ENDMETHOD.
ENDCLASS.
