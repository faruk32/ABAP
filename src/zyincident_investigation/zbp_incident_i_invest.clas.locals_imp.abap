CLASS lhc_incidentinvest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR incidentinvest RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR incidentinvest RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR incidentinvest RESULT result.
    METHODS sysdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR incidentinvest~sysdate.
    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION incidentinvest~print_form.
    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_incidentinvest IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'INC_INV'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD sysdate.
    READ ENTITIES OF zincident_i_invest IN LOCAL MODE
 ENTITY  incidentinvest
 ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_incident).
    LOOP AT it_incident INTO DATA(wa_incident).
      TRY.
          DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).
      MODIFY ENTITY IN LOCAL MODE zincident_i_invest
         UPDATE FIELDS ( zdate ztime )
         WITH VALUE #( ( %key = wa_incident-%key
                         %is_draft = wa_incident-%is_draft
                         zdate = systime_date
                         ztime = systime_local
                     %control = VALUE #(
                    zdate    = if_abap_behv=>mk-on
                    ztime    = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD print_form.
    TYPES : BEGIN OF st_xml,
              specify_1         TYPE zde_char50,
              specify_2         TYPE zde_char50,
              rec_by            TYPE zpatient_name,
              date              TYPE zdate,
              time              TYPE ztime,
              no_harm           TYPE i,
              near_miss         TYPE i,
              adverse_incident  TYPE i,
              sentinel_incident TYPE i,
              clinical          TYPE i,
              medication        TYPE i,
              fire              TYPE i,
              needle            TYPE i,
              security          TYPE i,
              radiation         TYPE i,
              vehicle           TYPE i,
              dietary           TYPE i,
              personal          TYPE i,
              violence          TYPE i,
              equipment         TYPE i,
              other             TYPE i,
              design            TYPE i,
              environment       TYPE i,
              failure           TYPE i,
              materials         TYPE i,
              functioning       TYPE i,
              maintenance       TYPE i,
              safety            TYPE i,
              space             TYPE i,
              other_enviro      TYPE i,
              supervision       TYPE i,
              lack_of_training  TYPE i,
              lack_of_appro     TYPE i,
              lack_of_exp       TYPE i,
              stress            TYPE i,
              housekeeping      TYPE i,
              poor              TYPE i,
              events            TYPE i,
              specify           TYPE i,
              root_val          TYPE zchar500,
              corrective_val    TYPE zchar500,
              member_1          TYPE zde_char25,
              member_1_design   TYPE zde_char25,
              member_2          TYPE zde_char25,
              member_2_design   TYPE zde_char25,
              member_3          TYPE zde_char25,
              member_3_design   TYPE zde_char25,
            END OF st_xml.
    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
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
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
    DATA: lv_cdate TYPE datum .

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.

    DATA: lt_xml TYPE STANDARD TABLE OF st_xml,
          wa_xml TYPE st_xml.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zincident_i_invest IN LOCAL MODE
    ENTITY incidentinvest ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_incident).

    LOOP AT it_incident ASSIGNING FIELD-SYMBOL(<fs_incident>).
      SELECT * FROM zincident_invest WHERE name = @<fs_incident>-name
               INTO TABLE @DATA(lt_incident_invest).
      wa_xml-specify_1 = <fs_incident>-specify.
      wa_xml-specify_2 = <fs_incident>-ospecify.
      wa_xml-rec_by = <fs_incident>-name.
      wa_xml-date = <fs_incident>-zdate.
      wa_xml-time = <fs_incident>-ztime.
      wa_xml-no_harm = COND #( WHEN <fs_incident>-noharm EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-near_miss = COND #( WHEN <fs_incident>-nearmiss EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-adverse_incident = COND #( WHEN <fs_incident>-adverse EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-sentinel_incident = COND #( WHEN <fs_incident>-sentinel EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-clinical = COND #( WHEN <fs_incident>-clinical EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-medication = COND #( WHEN <fs_incident>-medication EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-fire = COND #( WHEN <fs_incident>-fire EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-needle = COND #( WHEN <fs_incident>-needle EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-security = COND #( WHEN <fs_incident>-security EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-vehicle = COND #( WHEN <fs_incident>-vehicle EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-dietary = COND #( WHEN <fs_incident>-dietary EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-radiation   = COND #( WHEN <fs_incident>-radiation EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-personal = COND #( WHEN <fs_incident>-personal EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-violence = COND #( WHEN <fs_incident>-violence EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-equipment = COND #( WHEN <fs_incident>-equipment EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-other = COND #( WHEN <fs_incident>-otherincident EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-design = COND #( WHEN <fs_incident>-design EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-environment = COND #( WHEN <fs_incident>-environment EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-failure = COND #( WHEN <fs_incident>-failure EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-materials = COND #( WHEN <fs_incident>-improper EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-functioning   = COND #( WHEN <fs_incident>-inadequatefunction EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-maintenance = COND #( WHEN <fs_incident>-inadequatemain EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-safety = COND #( WHEN <fs_incident>-inadequatesafety EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-space = COND #( WHEN <fs_incident>-inadequatespace EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-other_enviro = COND #( WHEN <fs_incident>-otherenvi EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-supervision = COND #( WHEN <fs_incident>-inadequatesuper EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-lack_of_training = COND #( WHEN <fs_incident>-inadequatelack EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-lack_of_appro = COND #( WHEN <fs_incident>-lackappropriate EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-lack_of_exp = COND #( WHEN <fs_incident>-lackexp EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-stress   = COND #( WHEN <fs_incident>-personalfactor EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-housekeeping = COND #( WHEN <fs_incident>-poor EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-poor = COND #( WHEN <fs_incident>-poorlack EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-events = COND #( WHEN <fs_incident>-unforeseeable EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-specify = COND #( WHEN <fs_incident>-otherspecify EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-root_val = <fs_incident>-rootcause.
      wa_xml-corrective_val = <fs_incident>-corrective.
      wa_xml-member_1 = <fs_incident>-name1.
      wa_xml-member_1_design   = <fs_incident>-desig1.
      wa_xml-member_2 = <fs_incident>-name2.
      wa_xml-member_2_design = <fs_incident>-desig2.
      wa_xml-member_3 = <fs_incident>-name3.
      wa_xml-member_3_design = <fs_incident>-desig3.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zincident_trans_invest SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).


      TRY.
          "create HTTP destination by URL; API end point for API sand box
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
**********************************************************************
*                           Call Adobe Form
**********************************************************************

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZINCIDENT_INVEST_FORM' ).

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
          "create HTTP destination by URL; API End Point for API sand box
          DATA(lo_http_destination3_pres) =
    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZINCIDENT_INVEST_FORM/templates/ZINCIDENT_INVEST_FORM' ).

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

        CATCH cx_fp_ads_util INTO DATA(lx_fp_ads_util).
          DATA(pdf_error) = lx_fp_ads_util->get_longtext(  ).
          "handle exception
      ENDTRY.

      <fs_incident>-attachment = lv_pdf.
      <fs_incident>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Incident' <fs_incident>-name  '.PDF' INTO <fs_incident>-filename.

      MODIFY ENTITIES OF zincident_i_invest IN LOCAL MODE
      ENTITY incidentinvest
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_incident )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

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

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'INC_INV'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zincident_i_invest IN LOCAL MODE
      ENTITY incidentinvest
      ALL  FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_incident).

    LOOP AT lt_incident ASSIGNING FIELD-SYMBOL(<fs_incident>).
      APPEND VALUE #( %tky = <fs_incident>-%tky

       %field-specify = COND #( WHEN <fs_incident>-otherincident = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
       %field-ospecify = COND #( WHEN <fs_incident>-otherspecify = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )

        %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_incident>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
                                         ) TO result.
    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
