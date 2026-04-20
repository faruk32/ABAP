CLASS lhc_postoperative DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR postoperative RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR postoperative RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR postoperative RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION postoperative~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR postoperative~setpredefined_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_postoperative IMPLEMENTATION.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'POST_OPR'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zi_post_operative IN LOCAL MODE
     ENTITY postoperative ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_operatives).

    LOOP AT it_operatives ASSIGNING FIELD-SYMBOL(<fs_operative>).

      APPEND VALUE #(
   %tky = <fs_operative>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_operative>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   ) TO result.

    ENDLOOP.


  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'POST_OPR'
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

  METHOD print_form.

    TYPES: BEGIN OF st_xml,
             pname                 TYPE zi_post_operative-patientname,
             age                   TYPE zi_post_operative-age,
             sex                   TYPE zi_post_operative-sex,
             uhid                  TYPE string,
             inpno                 TYPE zi_post_operative-admid,
             consultant            TYPE zi_post_operative-consultant,
             picu_cb               TYPE i,
             nicu_cb               TYPE i,
             itu_cb                TYPE i,
             icu_cb                TYPE i,
             ward_cb               TYPE i,
             surgeryname           TYPE zi_post_operative-surgeryname,
             drug                  TYPE zi_post_operative-drugsused,
             procedure             TYPE zi_post_operative-ivfluid,
             input_ml              TYPE zi_post_operative-fluidinput,
             output_ml             TYPE zi_post_operative-fluidoutput,
             blood_ml              TYPE zi_post_operative-bloodloss,
             transfusion           TYPE zi_post_operative-bloodtransfusion,
             intraoperative        TYPE zi_post_operative-intraoperative,
             temperature           TYPE zi_post_operative-temperature,
             hr                    TYPE zi_post_operative-hr,
             rr                    TYPE zi_post_operative-rr,
             bp                    TYPE zi_post_operative-bp,
             crt                   TYPE zi_post_operative-crt,
             spo2                  TYPE zi_post_operative-spo2,
             peripheries           TYPE zi_post_operative-peripheries,
             inotropic             TYPE zi_post_operative-inotropic,
             drains                TYPE zi_post_operative-drains,
             uncuffed_cb           TYPE i,
             cuffed_cb             TYPE i,
             size_of_ett           TYPE zi_post_operative-ettsize,
             length_of_ett         TYPE zi_post_operative-ettlength,
             no_cb                 TYPE i,
             yes_cb                TYPE i,
             arrival_time          TYPE zi_post_operative-arrivaltime,
             anesthesiologist_name TYPE zi_post_operative-anesthesiologistname,
             anesthesiologist_sign TYPE zi_post_operative-anesthesiologistsign,
             doc_name              TYPE zi_post_operative-doctorname,
             doc_sign              TYPE zi_post_operative-doctorsign,
             advice_post_operative TYPE zi_post_operative-postopadvice,
             sysdate               TYPE datum,
             systime               TYPE timn,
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

    READ ENTITIES OF zi_post_operative IN LOCAL MODE
    ENTITY postoperative ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient) .


    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).

      SELECT SINGLE FROM zipd_adm
             FIELDS uhid
             WHERE adm_id = @<fs_patient>-admid
             INTO @DATA(lv_uhid) .

      wa_xml-pname = <fs_patient>-patientname .
      wa_xml-age = <fs_patient>-age .
      wa_xml-sex = <fs_patient>-sex .
      wa_xml-uhid =  lv_uhid .
      wa_xml-inpno = <fs_patient>-admid .
      wa_xml-consultant = <fs_patient>-consultant .
      wa_xml-picu_cb =  COND #( WHEN <fs_patient>-shiftto EQ 'PICU' THEN 1 ) .
      wa_xml-nicu_cb = COND #( WHEN <fs_patient>-shiftto EQ 'NICU' THEN 1 ) .
      wa_xml-icu_cb = COND #( WHEN <fs_patient>-shiftto EQ 'ICU' THEN 1 ) .
      wa_xml-itu_cb = COND #( WHEN <fs_patient>-shiftto EQ 'CTVS' THEN 1 ) .
      wa_xml-ward_cb = COND #( WHEN <fs_patient>-shiftto EQ 'WARD' THEN 1 ) .
      wa_xml-surgeryname = <fs_patient>-surgeryname .
      wa_xml-drug   = <fs_patient>-drugsused .
      wa_xml-procedure  = <fs_patient>-ivfluid .
      wa_xml-input_ml  = <fs_patient>-fluidinput .
      wa_xml-output_ml  = <fs_patient>-fluidoutput .
      wa_xml-blood_ml  = <fs_patient>-bloodloss .
      wa_xml-transfusion  = <fs_patient>-bloodtransfusion .
      wa_xml-intraoperative  = <fs_patient>-intraoperative .
      wa_xml-temperature  = <fs_patient>-temperature .
      wa_xml-hr  = <fs_patient>-hr .
      wa_xml-rr  = <fs_patient>-rr .
      wa_xml-bp  = <fs_patient>-bp .
      wa_xml-crt  = <fs_patient>-crt .
      wa_xml-spo2  = <fs_patient>-spo2 .
      wa_xml-peripheries  = <fs_patient>-peripheries .
      wa_xml-inotropic  = <fs_patient>-inotropic .
      wa_xml-drains  = <fs_patient>-drains .
      wa_xml-uncuffed_cb = COND #( WHEN <fs_patient>-ettube EQ 'UNCUFF' THEN 1 ) .
      wa_xml-cuffed_cb = COND #( WHEN <fs_patient>-ettube EQ 'CUFF' THEN 1 ) .
      wa_xml-size_of_ett  = <fs_patient>-ettsize .
      wa_xml-length_of_ett = <fs_patient>-ettlength .
      wa_xml-no_cb = COND #( WHEN <fs_patient>-surgeonnote EQ 'NO' THEN 1 ) .
      wa_xml-yes_cb = COND #( WHEN <fs_patient>-surgeonnote EQ 'YES' THEN 1 ) .
      wa_xml-arrival_time = <fs_patient>-arrivaltime .
      wa_xml-anesthesiologist_name = <fs_patient>-anesthesiologistname.
      wa_xml-anesthesiologist_sign = <fs_patient>-anesthesiologistsign.
      wa_xml-doc_name = <fs_patient>-doctorname .
      wa_xml-doc_sign = <fs_patient>-doctorsign .
      wa_xml-advice_post_operative = <fs_patient>-postopadvice .
      wa_xml-sysdate = sys_date .
      wa_xml-systime = systime_local  .


      CLEAR lv_uhid .

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_post_operative SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPOST_OPERATIVE_ADVICE' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPOST_OPERATIVE_ADVICE/templates/ZPOST_OPERATIVE_ADVICE' ).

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
              lo_web_http_request3_pres->set_text(
'{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZPOST_OPERATIVE_ADVICE/ZPOST_OPERATIVE_ADVICE"}' ).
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
*               iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf)
*               ev_pages        = DATA(lv_pages)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_patient>-attachment = lv_pdf.
      <fs_patient>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Post Operative Advice_' <fs_patient>-admid '_' <fs_patient>-patientname  '.PDF' INTO <fs_patient>-filename.

      MODIFY ENTITIES OF zi_post_operative IN LOCAL MODE
      ENTITY postoperative
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_patient )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zi_post_operative IN LOCAL MODE
      ENTITY postoperative
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zi_post_operative IN LOCAL MODE
     ENTITY postoperative ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_operatives).

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    LOOP AT it_operatives ASSIGNING FIELD-SYMBOL(<fs_operative>).
      IF <fs_operative>-admid IS NOT INITIAL.
        SELECT SINGLE full_name, zage, zgender, adm_under,
          adm_date, adm_time FROM zipd_adm WHERE adm_id = @<fs_operative>-admid INTO @DATA(ls_note).


        MODIFY ENTITIES OF zi_post_operative IN LOCAL MODE
        ENTITY postoperative UPDATE FIELDS ( patientname age sex consultant entrydate entrytime )
        WITH VALUE #( ( %key = <fs_operative>-%key
                        %is_draft = <fs_operative>-%is_draft
                        patientname = ls_note-full_name
                        age = ls_note-zage
                        sex = ls_note-zgender
                        consultant = ls_note-adm_under
                        entrydate = sys_date
                        entrytime = systime_local
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           consultant = if_abap_behv=>mk-on
                           entrydate = if_abap_behv=>mk-on
                           entrytime = if_abap_behv=>mk-on  ) ) ) .

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
