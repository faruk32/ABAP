CLASS lhc_ztransfer_i_order DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR transferorder RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR transferorder RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR transferorder RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR transferorder~setpredefined_data.
    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION transferorder~print_form RESULT result.
    METHODS validatemandatory FOR VALIDATE ON SAVE
      IMPORTING keys FOR transferorder~validatemandatory.
    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_ztransfer_i_order IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'TRANF_ORDR'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'TRANF_ORDR'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF ztransfer_i_order IN LOCAL MODE
    ENTITY transferorder ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_order).

    LOOP AT  lt_order INTO DATA(ls_order).

      APPEND VALUE #(
    %tky = ls_order-%tky

   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print_form  = COND #( WHEN ls_order-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.

    DATA(lv_timestamp) = utclong_current( ).

    READ ENTITIES OF ztransfer_i_order IN LOCAL MODE
ENTITY transferorder ALL FIELDS WITH
CORRESPONDING #( keys ) RESULT DATA(it_orders).

    LOOP AT it_orders ASSIGNING FIELD-SYMBOL(<fs_order>).
      IF <fs_order>-patientcode IS NOT INITIAL.
        SELECT SINGLE patient_id, full_name, zage, zgender, adm_under, alloc_bed,
          adm_date, adm_time FROM zipd_adm WHERE patient_id = @<fs_order>-patientcode INTO @DATA(ls_order).

        IF <fs_order>-fromsignature IS NOT INITIAL.
          SELECT SINGLE doctorid, doctorname FROM zdoctor_sign
            WHERE doctorname =  @ls_order-adm_under INTO @DATA(ls_doc_info).
        ENDIF.


        MODIFY ENTITIES OF ztransfer_i_order IN LOCAL MODE
        ENTITY transferorder UPDATE FIELDS ( patientname age sex frombed fromdr fromtimestamp fromsignature )
        WITH VALUE #( ( %key = <fs_order>-%key
                        %is_draft = <fs_order>-%is_draft
                        patientname = ls_order-full_name
                        age = ls_order-zage
                        sex = ls_order-zgender
                        frombed = ls_order-alloc_bed
                        fromdr  = ls_order-adm_under
                        fromtimestamp = utclong_current( )
                        fromsignature = | { ls_doc_info-doctorid } { '-' } { ls_doc_info-doctorname }|
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           frombed = if_abap_behv=>mk-on
                           fromdr = if_abap_behv=>mk-on
                           fromtimestamp = if_abap_behv=>mk-on
                           fromsignature = if_abap_behv=>mk-on  ) ) ) .

      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD print_form.

    TYPES:

      BEGIN OF st_xml,
        patientcode      TYPE zadm_id,
        patientname      TYPE zpatient_name,
        age              TYPE string,
        sex              TYPE zgender,
        fromdr           TYPE zdocname,
        frombed          TYPE zalloc_bed,
        todr             TYPE zdocname,
        tobed            TYPE zalloc_bed,
        provdiagnosis    TYPE c LENGTH 1000,
        currentstatus    TYPE c LENGTH 1000,
        shiftingreason   TYPE c LENGTH 500,
        furtherpan       TYPE c LENGTH 500,
        medication       TYPE c LENGTH 500,
        fromtimestamp    TYPE string,
        fromregistration TYPE zde_char100,
        totimestamp      TYPE string,
        toregistration   TYPE zde_char100,
        fromsign         TYPE c LENGTH 500,
        tosign           TYPE c LENGTH 500,
      END OF st_xml,

      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,

      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body.

    DATA: lt_xml TYPE STANDARD TABLE OF st_xml,
          wa_xml TYPE st_xml.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF ztransfer_i_order IN LOCAL MODE
    ENTITY transferorder ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_orders).

    LOOP AT it_orders ASSIGNING FIELD-SYMBOL(<fs_order>).
      SELECT * FROM ztransfer_order WHERE zuuid = @<fs_order>-zuuid INTO TABLE @DATA(lt_orders).

      SHIFT <fs_order>-age LEFT DELETING LEADING '0'.
      wa_xml-patientcode      = <fs_order>-patientcode.
      wa_xml-patientname      = <fs_order>-patientname.
      wa_xml-age              = <fs_order>-age.
      wa_xml-sex              = <fs_order>-sex.
      wa_xml-fromdr           = <fs_order>-fromdr.
      wa_xml-frombed          = <fs_order>-frombed.
      wa_xml-todr             = <fs_order>-todr.
      wa_xml-tobed            = <fs_order>-tobed.
      wa_xml-provdiagnosis    = <fs_order>-provdiagnosis.
      wa_xml-currentstatus    = <fs_order>-currentstatus.
      wa_xml-shiftingreason   = <fs_order>-shiftingreason.
      wa_xml-furtherpan       = <fs_order>-furtherpan.
      wa_xml-medication       = <fs_order>-medication.
      wa_xml-fromregistration = <fs_order>-fromregistration.
      wa_xml-toregistration   = <fs_order>-toregistration.
      wa_xml-fromsign         = <fs_order>-fromsignature.
      wa_xml-tosign           =  <fs_order>-tosignature.

*      cl_abap_tstmp=>utclong2tstmp(
*        EXPORTING
*          utclong   = <fs_order>-fromtimestamp
*        RECEIVING
*          timestamp = wa_xml-fromtimestamp
*      ).
*
*
*      cl_abap_tstmp=>utclong2tstmp(
*        EXPORTING
*          utclong   = <fs_order>-totimestamp
*        RECEIVING
*          timestamp = wa_xml-totimestamp
*      ).

      cl_abap_utclong=>to_system_timestamp(
        EXPORTING
          utc_tstmp   = <fs_order>-fromtimestamp
        IMPORTING
          system_date = DATA(lv_date)
          system_time = DATA(lv_time)
      ).

      wa_xml-fromtimestamp = |{ lv_date DATE = USER } { lv_time TIME = USER }|.
      wa_xml-totimestamp = |{ <fs_order>-zdate DATE = USER } { <fs_order>-ztime TIME = USER }|.

      "CONCATENATE lv_date lv_time INTO wa_xml-fromtimestamp SEPARATED BY space.
      CLEAR: lv_date, lv_time.

*      cl_abap_utclong=>to_system_timestamp(
*        EXPORTING
*          utc_tstmp   = <fs_order>-totimestamp
*        IMPORTING
*          system_date = lv_date
*          system_time = lv_time
*      ).

*      wa_xml-totimestamp = |{ lv_date DATE = USER } { lv_time TIME = USER }|.

*CONCATENATE lv_date lv_time INTO wa_xml-totimestamp SEPARATED BY space.
*CATCH cx_sy_conversion_no_date_time.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztransfer_order SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_pres) =
            cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

          "adding headers
          DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
          lo_web_http_request_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_pres) = http_response_pres->get_status( ).
          DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


          DATA(cookies_pres) = http_response_pres->get_cookies(  ).
          DATA(http_response_body_pres) =  http_response_pres->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                                ).
          LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
            lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                           i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
          ENDLOOP.
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
          DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
          DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
          DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

      LOOP AT itab_pres INTO DATA(ls_tab_pres).

        IF sy-tabix EQ 1.
          SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZTRANSFER_ORDER' ).

          "create HTTP client by destination
          DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

          "adding headers
          DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
          lo_web_http_request2_pres->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
          DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


          DATA lr_data_pres TYPE REF TO data.
          lr_data_pres = /ui2/cl_json=>generate(
            json        = lv_response2_pres
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data_pres IS BOUND.
            ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
            __json2abap(
              EXPORTING
                ir_input_data = <data3>
              CHANGING
                cr_abap_data  = rs_form
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZTRANSFER_ORDER/templates/ZTRANSFER_ORDER' ).

          "create HTTP client by destination
          DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

          "adding headers
          DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
          lo_web_http_request3_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.
          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      DATA lr_data4 TYPE REF TO data.
      lr_data4 = /ui2/cl_json=>generate(
        json        = lv_response3_pres
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data4 IS BOUND.
        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
        __json2abap(
          EXPORTING
            ir_input_data = <data4>
          CHANGING
            cr_abap_data  = rs_template
        ).
      ENDIF.

**********************************************************************
      TRY.
          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
*             iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf)
*             ev_pages        = DATA(lv_pages)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_order>-attachment = lv_pdf.
      <fs_order>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Transfer Order ' <fs_order>-patientname  '.PDF' INTO <fs_order>-filename.

      MODIFY ENTITIES OF ztransfer_i_order IN LOCAL MODE
      ENTITY transferorder
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_orders )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF ztransfer_i_order IN LOCAL MODE
      ENTITY transferorder
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).



    ENDLOOP.
  ENDMETHOD.

  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validatemandatory.

    READ ENTITIES OF ztransfer_i_order IN LOCAL MODE
 ENTITY transferorder ALL FIELDS WITH
 CORRESPONDING #( keys ) RESULT DATA(it_orders).

    LOOP AT it_orders ASSIGNING FIELD-SYMBOL(<fs_order>).
      IF <fs_order>-todr IS INITIAL OR
      <fs_order>-provdiagnosis IS INITIAL OR
      <fs_order>-currentstatus IS INITIAL OR
      <fs_order>-shiftingreason IS INITIAL OR
      <fs_order>-furtherpan IS INITIAL OR
      <fs_order>-medication IS INITIAL OR
      <fs_order>-fromsignature IS INITIAL OR
      <fs_order>-fromregistration IS INITIAL.

        APPEND VALUE #(
               %key = <fs_order>-%key
               %msg = new_message_with_text(
           text = 'Please fill all the mandatory fields.'
           severity = if_abap_behv_message=>severity-error
         )
             ) TO reported-transferorder.

        APPEND VALUE #(
            %key = <fs_order>-%key
           ) TO failed-transferorder .

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
