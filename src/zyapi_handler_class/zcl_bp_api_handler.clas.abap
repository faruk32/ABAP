CLASS zcl_bp_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CONSTANTS: Comm_Scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE'.
    CONSTANTS: service_id TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZHIMS_PAT_REG_OBS_REST'.
    INTERFACES: if_oo_adt_classrun.
    TYPES: tt_bp_address_create TYPE STANDARD TABLE OF zpatient_reg_scom=>tys_a_business_partner_addre_2 WITH NON-UNIQUE
         DEFAULT KEY.
    TYPES: tyt_bp_role TYPE TABLE OF zpatient_reg_scom=>tys_a_business_partner_role_ty WITH NON-UNIQUE
         DEFAULT KEY.
    TYPES: tyt_bp_email TYPE TABLE OF zpatient_reg_scom=>tys_a_bpaddress_independent__2-email_address WITH NON-UNIQUE
         DEFAULT KEY.
    TYPES: tyt_bp_mobile TYPE TABLE OF zpatient_reg_scom=>tys_a_bpaddress_independent__4-mobile_phone_number WITH NON-UNIQUE
         DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zpatient_reg_scom=>tys_a_business_partner_type AS bp.
    TYPES   to_business_partner_addres TYPE tt_bp_address_create.
    TYPES   to_business_partner_role TYPE tyt_bp_role.
    TYPES   to_address_independent_ema TYPE tyt_bp_email.
    TYPES   to_address_independent_mob TYPE tyt_bp_email.
    TYPES: END OF ty_s_deep_create.

    METHODS: CustomerCreate
      IMPORTING ls_bp_data      TYPE zpatient_reg_scom=>tys_a_business_partner_type
                lt_address_data TYPE tt_bp_address_create
                lv_mobile       TYPE zphone_no OPTIONAL
                lv_email        TYPE zemail OPTIONAL
                lt_role         TYPE tyt_bp_role OPTIONAL
      RETURNING VALUE(result)   TYPE ty_s_deep_create
      RAISING   cx_static_check.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BP_API_HANDLER IMPLEMENTATION.


  METHOD customercreate.

    DATA:

*      it_property_path TYPE /iwbep/if_cp_runtime_types=>ty_t_property_path,
      ls_deep_data     TYPE ty_s_deep_create,
      ls_business_data TYPE ty_s_deep_create, " For Response

      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create.

    TRY.
        " Create http client
        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = comm_scenario "'ZCSCEN_API_HANDLE'
                                                         service_id = service_id "'ZHIMS_PAT_REG_OBS_REST'
                                                         ).
            lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
          CATCH cx_web_http_client_error  cx_http_dest_provider_error   INTO DATA(lx_web_http_client_error).
        ENDTRY.
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZPATIENT_REG_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.

        MOVE-CORRESPONDING ls_bp_data TO ls_deep_data.
        ls_deep_data-to_business_partner_addres = lt_address_data.
        ls_deep_data-to_business_partner_role = lt_role.
        ls_deep_data-to_address_independent_ema = VALUE #( ( lv_email ) ).
        ls_deep_data-to_address_independent_mob = VALUE #( ( lv_mobile ) ).

        DATA it_property TYPE TABLE OF string.
        DATA it_address_property TYPE TABLE OF string.
        DATA it_role_property TYPE TABLE OF string.
        DATA it_email_property TYPE TABLE OF string.
        DATA it_mobile_property TYPE TABLE OF string.
        it_property = VALUE #(
                              ( |BUSINESS_PARTNER_CATEGORY| )
                              ( |BUSINESS_PARTNER_GROUPING| )
                              ( |BUSINESS_PARTNER_UUID| )
                              ( |CREATED_BY_USER| )
                              ( |CREATION_DATE| )
                              ( |CREATION_TIME| )
                              ( |CORRESPONDENCE_LANGUAGE| )
                              ( |FIRST_NAME| )
                              ( |MIDDLE_NAME| )
                              ( |LAST_NAME| )
                              ( |IS_MALE| )
                              ( |IS_FEMALE| )
                                      ).
        it_address_property = VALUE #(

                              ( |ADDRESS_ID| )
                              ( |CITY_NAME| )
                              ( |COUNTRY| )
                              ( |COUNTY| )
                              ( |STREET_NAME| )
                              ( |POBOX| )
                              ( |POSTAL_CODE| )
                                      ).
        it_role_property = VALUE #(
                              ( |BUSINESS_PARTNER_ROLE| )
                                      ).
        it_email_property = VALUE #(
                              ( |EMAIL_ADDRESS| )
                                      ).
        it_mobile_property = VALUE #(
                              ( |MOBILE_PHONE_NUMBER| )
                                      ).
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_BUSINESS_PARTNER' )->create_request_for_create( ).

        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_property  ).
        lo_data_description_node->add_child( 'TO_BUSINESS_PARTNER_ADDRES' )->set_properties( it_address_property ).
        lo_data_description_node->add_child( 'TO_BUSINESS_PARTNER_ROLE' )->set_properties( it_role_property ).
        lo_data_description_node->add_child( 'TO_ADDRESS_INDEPENDENT_EMA' )->set_properties( it_email_property ).
        lo_data_description_node->add_child( 'TO_ADDRESS_INDEPENDENT_MOB' )->set_properties( it_mobile_property ).
        lo_request->set_deep_business_data(
                is_business_data    = ls_deep_data
                io_data_description = lo_data_description_node ).
*        lo_request->set_business_data( is_business_data = ls_bp_data ).

        lo_response = lo_request->execute( ).
        lo_request->check_execution( ).
        lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).

        result = ls_business_data.

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).

        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_bp           TYPE zpatient_reg_scom=>tys_a_business_partner_type,
          lt_address_data TYPE tt_bp_address_create,
          ls_address      TYPE LINE OF tt_bp_address_create,
          gender          TYPE c LENGTH 10.
    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        ls_bp-business_partner_uuid = cl_system_uuid=>if_system_uuid_static~create_uuid_c32( ).
      CATCH cx_uuid_error INTO DATA(r_uuid_exc).
    ENDTRY.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    ls_bp-business_partner_category = '1'.

    ls_bp-business_partner_grouping = 'ZPAT'.
    TRY.
*        ls_bp-created_by_user = cl_abap_context_info=>get_user_business_partner_id(  ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    ls_bp-creation_date = sys_date.
    ls_bp-creation_time = systime_local.

    TRY.
        ls_bp-correspondence_language = 'EN'.  "cl_abap_context_info=>get_user_language_abap_format(  ).
      CATCH cx_abap_context_info_error INTO DATA(lx_langu).
        "handle exception
    ENDTRY.


    ls_bp-first_name = 'Farhana'.
    ls_bp-middle_name = 'Rajib'.
    ls_bp-last_name = 'Shaikh'.
    gender = 'MALE'.
    IF gender = 'MALE' OR gender = 'BOY'.
      ls_bp-is_male = abap_true.
      ls_bp-is_female = abap_false.
      ls_bp-is_sex_unknown = abap_false.
    ELSEIF gender = 'OTHERS'.
      ls_bp-is_male = abap_false.
      ls_bp-is_female = abap_false.
    ELSE.
      ls_bp-is_male = abap_false.
      ls_bp-is_female = abap_true.
      ls_bp-is_sex_unknown = abap_false.
    ENDIF.
    "   Business Partner Address
    ls_address-address_id = '1'.
    ls_address-city_name = 'Kolkata'.
    ls_address-country = 'IN'.
    ls_address-county = 'Purbasinthi'.
    ls_address-street_name = '558, Mg Road'.
    ls_address-pobox = 'Dumdum'.
    ls_address-postal_code = '700091'.
    APPEND ls_address TO lt_address_data.

    TRY.
        DATA(ls_response) = customercreate(
             ls_bp_data      = ls_bp
             lt_address_data = lt_address_data
           ).
        out->write( ls_response-business_partner ).
      CATCH cx_static_check.
        "handle exception
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
