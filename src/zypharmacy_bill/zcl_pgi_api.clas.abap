CLASS zcl_pgi_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_s_pgi.
             INCLUDE TYPE ypharmacy_bill_scom=>tys_a_outb_delivery_header_typ.
    TYPES: END OF ty_s_pgi.

    METHODS: pgicreate
      IMPORTING ls_pgi_data   TYPE ypharmacy_bill_scom=>tys_a_outb_delivery_header_typ
      EXPORTING lv_error      TYPE string
      RETURNING VALUE(result) TYPE ty_s_pgi
      RAISING   cx_static_check.

  PROTECTED SECTION.
  PRIVATE SECTION.

    METHODS execute_action
      IMPORTING i_action_name      TYPE string
                i_query_parameters TYPE if_web_http_request=>name_value_pairs OPTIONAL
      RETURNING VALUE(response)    TYPE string
      RAISING   cx_http_dest_provider_error
                cx_web_http_client_error .


ENDCLASS.



CLASS ZCL_PGI_API IMPLEMENTATION.


  METHOD execute_action.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA: lv_com_password TYPE string.
    DATA: lv_url TYPE string.
    SELECT SINGLE password, zurl FROM zuser_com_arr WHERE commuser EQ 'ZBP_USER' INTO ( @lv_com_password, @lv_url ).

    http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                  ( name = if_web_http_header=>content_type value =  |application/json|  )
                                  ( name = 'x-csrf-token' value = 'fetch' )
                                  ( name = 'config_authType' value = 'Basic' )
(  name = 'config_actualUrl' value = lv_url )
(  name = 'config_urlPattern' value = 'https://{host}:{port}/sap/opu/odata/sap/API_OUTBOUND_DELIVERY_SRV;v=0002' )
(  name = 'config_apiName' value = 'API_OUTBOUND_DELIVERY_SRV_0002' )
(  name = 'DataServiceVersion' value = '2.0' )
( name =  'If-Match' value = '*' )
                                  ).

    DATA(service_relative_url) = '/sap/opu/odata/sap/API_OUTBOUND_DELIVERY_SRV;v=0002/'.

    "Destination Required for Basic Authentication. Credentials are stored in the SAP BTP destination service
    DATA(lo_destination) = cl_http_destination_provider=>create_by_url( lv_url ).
    DATA(relative_url) = |{ service_relative_url }|.
    DATA(http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

    "remove any white spaces since the method set_uri_path does not check for white spaces
    CONDENSE relative_url NO-GAPS.

    " GET CSRF token
    http_client->get_http_request( )->set_uri_path( i_uri_path = relative_url ).
    http_client->get_http_request( )->set_authorization_basic( i_username = 'ZBP_USER' i_password = lv_com_password ).
    http_client->get_http_request( )->set_header_fields( http_header_fields ).

    DATA(http_response) = http_client->execute( if_web_http_client=>get ).  "--> works
    DATA(http_status_code) = http_response->get_status( ).
    DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).
    DATA(cookies) = http_response->get_cookies(  ).
    DATA(http_response_body) =  http_response->get_text( ). "t



    " Prepare POST request
    IF demo_mode = abap_false.
      relative_url = |{ service_relative_url }{ i_action_name }?{ i_query_parameters[ 1 ]-name }= '{ i_query_parameters[ 1 ]-value }' |.
      "remove any white spaces since the method set_uri_path does not check for white spaces
      CONDENSE relative_url NO-GAPS.
    ELSE.
      EXIT.
    ENDIF.

    http_client->get_http_request( )->set_uri_path( i_uri_path = relative_url ).

    http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                  ( name = 'x-csrf-token' value =  x_csrf_token )
                                  ).

    LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies>).
      http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies>-name i_path = <fs_cookies>-path i_value = <fs_cookies>-value
                                                     i_domain = <fs_cookies>-domain i_expires = <fs_cookies>-expires i_secure = <fs_cookies>-secure ).
    ENDLOOP.
    http_client->get_http_request( )->set_header_fields( http_header_fields ).


    http_response = http_client->execute( if_web_http_client=>post ).
    http_status_code = http_response->get_status( ).
    response =  http_response->get_text( ).



  ENDMETHOD.


  METHOD pgicreate.

    DATA query_parameters TYPE if_web_http_request=>name_value_pairs  .
    DATA action_name TYPE string.

    query_parameters = VALUE #( ( name = 'DeliveryDocument' value = ls_pgi_data-delivery_document ) ).
    action_name = 'PostGoodsIssue'.

    TRY.
        DATA(response) = execute_action(
          EXPORTING
            i_action_name        = action_name
            i_query_parameters   = query_parameters
        ).
*        out->write( |response: { response } | ).
      CATCH cx_http_dest_provider_error INTO DATA(http_dest_provider_error).
        lv_error = http_dest_provider_error->get_longtext(  ).
        "handle exception
*        out->write( http_dest_provider_error->get_longtext(  ) ).
      CATCH cx_web_http_client_error INTO DATA(web_http_client_error).
        lv_error = web_http_client_error->get_longtext(  ).
        "handle exception
*        out->write( web_http_client_error->get_longtext(  ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
