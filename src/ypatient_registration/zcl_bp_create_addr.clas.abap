CLASS zcl_bp_create_addr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BP_CREATE_ADDR IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
*DATA(lo_service_consumption_model) = xco_cp_abap_repository=>object->srvc->for( 'API_SALES_ORDER_SRV' ).
*  Declarations """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    TYPES: tt_addressusage TYPE zpatient_reg_scom=>tyt_a_bu_pa_address_usage_type." WITH NON-UNIQUE DEFAULT KEY.
*    TYPES: tys_test TYPE /iwbep/if_cp_
    TYPES: BEGIN OF ty_s_deep_create .
             INCLUDE TYPE zpatient_reg_scom=>tys_a_business_partner_addre_2 AS Address.
    TYPES:   to_AddressUsage TYPE  tt_addressusage,
           END OF ty_s_deep_create.
    DATA   selected_properties  TYPE /iwbep/if_cp_runtime_types=>ty_t_property_path.
    APPEND 'BUSINESS_PARTNER' TO  selected_properties .
    APPEND 'TO_ADDRESS_USAGE' TO  selected_properties .
    DATA:
      ls_business_data     TYPE  zpatient_reg_scom=>tys_a_business_partner_addre_2,
*      ls_business_data2  TYPE  /itapc1/a_salesorderitem,

      ls_bupausage_data    TYPE zpatient_reg_scom=>tys_a_bu_pa_address_usage_type,
      ls_deepBupa          TYPE ty_s_deep_create,
*      ls_business_data TYPE ,
      lo_http_client       TYPE REF TO if_web_http_client,
      lo_client_proxy      TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request           TYPE REF TO /iwbep/if_cp_request_create,
      lo_response          TYPE REF TO /iwbep/if_cp_response_create,
      ls_addressusage_data TYPE zpatient_reg_scom=>tys_a_bu_pa_address_usage_type.

*      """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    TRY.
        DATA(v_guid) = cl_system_uuid=>if_system_uuid_static~create_uuid_c32( ).
      CATCH cx_uuid_error INTO DATA(r_uuid_exc).
    ENDTRY.
    TRY.
        " Create http client
        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = 'ZTEST' ).
          CATCH cx_http_dest_provider_error.
            "handle exception
        ENDTRY.
*                                             comm_system_id = '<Comm System Id>'
*                                             service_id     = '<Service Id>' ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZPATIENT_REG_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.

* Prepare business data




* Prepare business data
        ls_business_data = VALUE #(
                  business_partner            = '14030'
*                  address_id                  = '123'
                  validity_start_date         = 20240916123000
                  validity_end_date           = 99990101123000
                  address_uuid                = v_guid
                  country                     = 'IN'
                  language                    = 'EN'
                  postal_code                 = '733121'
                  region                      = 'WB'
                  street_name                 = 'TEST'
                   ).
        ls_bupausage_data = VALUE #(
         business_partner = '14030'
         validity_start_date = 20240927123000
         address_usage        = 'XXDEFAULT'
         standard_usage       = abap_true
         validity_end_date = 99990927123000


        ).
        MOVE-CORRESPONDING ls_business_data TO ls_deepbupa.
        ls_deepbupa-to_addressusage = VALUE tt_addressusage( (  ls_bupausage_data ) ).
*        Create property list for Header
        DATA it_property TYPE STANDARD TABLE OF string.
        APPEND 'BUSINESS_PARTNER' TO it_property.
        APPEND 'VALIDITY_START_DATE' TO it_property.
        APPEND 'VALIDITY_END_DATE' TO it_property.
        APPEND 'ADDRESS_UUID' TO it_property.
        APPEND 'COUNTRY' TO it_property.
        APPEND 'LANGUAGE' TO it_property.
        APPEND 'POSTAL_CODE' TO it_property.
        APPEND 'REGION' TO it_property.
        APPEND 'STREET_NAME' TO it_property.
*        Create property list for Address Usage
        DATA it_deep_property TYPE STANDARD TABLE OF string.
        APPEND 'ADDRESS_USAGE' TO it_deep_property.
        APPEND 'STANDARD_USAGE' TO it_deep_property.
        " Navigate to the resource and create a request for the create operation
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_BUSINESS_PARTNER_ADDRESS' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_property  ).
*        lo_data_description_node->set_properties( VALUE #(
*                                                            ( |BUSINESS_PARTNER| )
**                                                            ( |VALIDITYSTARTDATE| )
**                                                            ( |VALIDITYENDDATE| )
*                                                            ( |ADDRESS_USAGE| )
*                                                          )
*                                                 ).
*        lo_data_description_node->add_child( 'TO_ADDRESS_USAGE' )->set_properties( it_deep_property ).
        lo_data_description_node->add_child( 'TO_ADDRESSUSAGE' )->set_properties( it_deep_property ).
        " Set the business data for the created entity
        lo_request->set_select_properties( selected_properties ).
        lo_request->set_deep_business_data(
        is_business_data = ls_deepbupa
        io_data_description = lo_data_description_node
        )
        .
*        lo_request->set_business_data( ls_business_data ).

        " Execute the request
*        DATA(lo_check_execution) = lo_request->check_execution( ).
*        lo_response = lo_request->execute( ).
        DATA(lo_resource_child) = lo_client_proxy->create_resource_for_entity_set( 'A_BU_PA_ADDRESS_USAGE' )->navigate_with_key(
        ls_business_data ).
        DATA(lo_request_child) = lo_resource_child->create_request_for_read(  ).
*        DATA(lo_response_child) = lo_request_child->execute(  ).
*        lo_response_child->get_business_data( IMPORTING es_business_data =  ls_addressusage_data ).
        DATA(lo_update_request) = lo_resource_child->create_request_for_update( /iwbep/if_cp_request_update=>gcs_update_semantic-put ).
*        DATA(lo_update_request) = lo_resource_child->navigate_to_optional(  )
        ls_addressusage_data-address_usage = ls_bupausage_data-address_usage.
        ls_addressusage_data-standard_usage = abap_true.
        lo_update_request->set_business_data(
          is_business_data = ls_addressusage_data
*          it_provided_property = it_deep_property
        ).
        lo_update_request->execute( ).
        lo_request->execute( ).
        " Get the after image
*lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        DATA(lv_http_status_code) = lx_remote->http_status_code.
        DATA(lv_http_status_message) = lx_remote->http_status_message.
        DATA(lv_error_body) = lx_remote->http_error_body.
        DATA(ls_odata_error) = lx_remote->s_odata_error.
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        " Handle Exception
        DATA(lv_client_error_text) = lx_gateway->get_text( ).

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.
ENDCLASS.
