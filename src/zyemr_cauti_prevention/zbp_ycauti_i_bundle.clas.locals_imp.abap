CLASS lhc_bundle DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR bundle RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR bundle RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR bundle RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION bundle~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR bundle~setpredefined_data.

    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:
      __get_request
        RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request,
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data,
      __execute
        IMPORTING
                  i_method           TYPE if_web_http_client=>method
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response.

ENDCLASS.

CLASS lhc_bundle IMPLEMENTATION.

  METHOD get_instance_features.
*    TRY.
*        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
*      CATCH cx_abap_context_info_error.
*        "handle exception
*    ENDTRY.
*
*    SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'CAUT_BUNDLE'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth_seritem).
*
*    READ ENTITIES OF ZYCAUTI_I_BUNDLE IN LOCAL MODE
*     ENTITY bundle ALL FIELDS WITH
*     CORRESPONDING #( keys ) RESULT DATA(it_bundle).
*
*    LOOP AT it_bundle ASSIGNING FIELD-SYMBOL(<fs_bundle>).
*
*      APPEND VALUE #(
*   %tky = <fs_bundle>-%tky
*
*  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
*                                  THEN if_abap_behv=>fc-o-enabled
*                                  ELSE if_abap_behv=>fc-o-disabled )
*   %action-print_form  = COND #( WHEN <fs_bundle>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
*                                  THEN if_abap_behv=>fc-o-enabled
*                                  ELSE if_abap_behv=>fc-o-disabled )
*  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
*                                  THEN if_abap_behv=>fc-o-enabled
*                                  ELSE if_abap_behv=>fc-o-disabled )
*   ) TO result.
*
*    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
*    TRY.
*        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
*      CATCH cx_abap_context_info_error.
*        ""handle exception
*    ENDTRY.
*    SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'CAUT_BUNDLE'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth).
*
*    IF requested_authorizations-%create = if_abap_behv=>mk-on.
*      IF ls_auth-createflag = abap_true.
*        result-%create =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%create =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
  ENDMETHOD.

  METHOD print_form.

    TYPES:
      " 1. Line type for MAIN_SHIFT table
      BEGIN OF ty_main_shift,
        main_sub1_shift      TYPE string,
        main_sub1_daysno     TYPE string,
        main_sub1_cdrain     TYPE string,
        main_sub1_keep       TYPE string,
        main_sub1_unobflow   TYPE string,
        main_sub1_meatal     TYPE string,
        main_sub1_securecath TYPE string,
        main_sub1_review     TYPE string,
        main_sub1_prosecure  TYPE string,
        main_sub1_approprit  TYPE string,
        main_sub1_sign       TYPE string,


        main_sub2_shift      TYPE string,
        main_sub2_daysno     TYPE string,
        main_sub2_cdrain     TYPE string,
        main_sub2_keep       TYPE string,
        main_sub2_unobflow   TYPE string,
        main_sub2_meatal     TYPE string,
        main_sub2_securecath TYPE string,
        main_sub2_review     TYPE string,
        main_sub2_prosecure  TYPE string,
        main_sub2_approprit  TYPE string,
        main_sub2_sign       TYPE string,

        main_sub3_shift      TYPE string,
        main_sub3_daysno     TYPE string,
        main_sub3_cdrain     TYPE string,
        main_sub3_keep       TYPE string,
        main_sub3_unobflow   TYPE string,
        main_sub3_meatal     TYPE string,
        main_sub3_securecath TYPE string,
        main_sub3_review     TYPE string,
        main_sub3_prosecure  TYPE string,
        main_sub3_approprit  TYPE string,
        main_sub3_sign       TYPE string,
      END OF ty_main_shift,

      ttt_main_shift TYPE STANDARD TABLE OF ty_main_shift WITH DEFAULT KEY.

    DATA: tt_main_shift TYPE STANDARD TABLE OF ty_main_shift WITH DEFAULT KEY,
          wa_main_shift TYPE ty_main_shift.

    TYPES:
      " 2. Line type for VROW table
      BEGIN OF ty_vrow,
        main_date  TYPE string,
        main_shift TYPE ttt_main_shift,
      END OF ty_vrow,
      tt_vrow TYPE STANDARD TABLE OF ty_vrow WITH DEFAULT KEY.

    DATA: tt_vrow TYPE STANDARD TABLE OF ty_vrow WITH DEFAULT KEY,
          wa_vrow TYPE ty_vrow.
    TYPES:
      " 2." INS fields
      BEGIN OF ty_ivrow,
        ins_date       TYPE string,
        ins_shift      TYPE string,
        ins_daysno     TYPE string,
        ins_indcathe   TYPE string,
        ins_washand    TYPE string,
        ins_sterile    TYPE string,
        ins_urethral   TYPE string,
        ins_catheby    TYPE string,
        ins_allowurine TYPE string,
      END OF ty_ivrow,
      tt_ivrow TYPE STANDARD TABLE OF ty_ivrow WITH DEFAULT KEY.

    DATA: tt_ivrow TYPE STANDARD TABLE OF ty_ivrow WITH DEFAULT KEY,
          wa_ivrow TYPE ty_ivrow.

    TYPES:
      " 3. Main ROOT Structure
      BEGIN OF ty_root,
        " Header fields
        pname         TYPE string,
        age           TYPE string,
        sex           TYPE string,
        nconsultant   TYPE string,
        zdate         TYPE string,
        ztime         TYPE string,
        uhid_no       TYPE string,
        time_cathe    TYPE string,
        date_cathe    TYPE string,
        silicon_cathe TYPE string,
        normal_cathe  TYPE string,
        ivrow         TYPE tt_ivrow,
        vrow          TYPE tt_vrow,
      END OF ty_root.

    " Data declaration to use in CALL TRANSFORMATION
    DATA: gs_root TYPE ty_root.
    " --- ADS API Types ---
    TYPES: BEGIN OF ty_template_body,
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
           BEGIN OF ty_form_body,
             form_name   TYPE c LENGTH 30,
             description TYPE c LENGTH 280,
             note        TYPE c LENGTH 30,
           END OF ty_form_body,
           tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name.
    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
    DATA: lv_pdf_output   TYPE xstring,
          lv_xml_data     TYPE xstring,
          lv_bearer_token TYPE string.
    DATA: lv_form_name TYPE string.
    TYPES: BEGIN OF ty_distinct_date,
             maindate TYPE zdate,
           END OF ty_distinct_date.

    DATA: it_unique_dates TYPE STANDARD TABLE OF ty_distinct_date.
    DATA: ls_unique_date  TYPE ty_distinct_date.

    " --- B. DATA RETRIEVAL ---
    READ ENTITIES OF zycauti_i_bundle IN LOCAL MODE
      ENTITY bundle
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(it_bundle_pdf).

    READ ENTITIES OF zycauti_i_bundle IN LOCAL MODE
      ENTITY bundle BY \_Orders
      ALL FIELDS WITH CORRESPONDING #( it_bundle_pdf )
      RESULT DATA(it_main_pdf).

    " --- C. MAIN LOOP ---
    LOOP AT it_bundle_pdf ASSIGNING FIELD-SYMBOL(<fs_bundle_pdf>).

      IF <fs_bundle_pdf>-%is_draft NE if_abap_behv=>mk-off.
        CONTINUE.
      ENDIF.
      SHIFT  <fs_bundle_pdf>-nodays  LEFT DELETING LEADING '0'.
      SHIFT  <fs_bundle_pdf>-nodays LEFT DELETING LEADING '0'.
      SHIFT  <fs_bundle_pdf>-age LEFT DELETING LEADING '0'.
      gs_root-pname        = <fs_bundle_pdf>-patientname  .
      gs_root-age          = <fs_bundle_pdf>-age  .
      gs_root-sex          = <fs_bundle_pdf>-sex  .
      gs_root-nconsultant  = <fs_bundle_pdf>-consultant  .
      gs_root-zdate        = <fs_bundle_pdf>-zdate  .
      gs_root-ztime        = <fs_bundle_pdf>-ztime  .
      gs_root-uhid_no      = <fs_bundle_pdf>-patientid  .
      gs_root-time_cathe   = <fs_bundle_pdf>-timecath  .
      gs_root-date_cathe   = <fs_bundle_pdf>-datecath  .

      IF <fs_bundle_pdf>-cathtype = 'SILICON'.
        gs_root-normal_cathe = 1.
      ELSEIF <fs_bundle_pdf>-cathtype = 'NORMAL CATHETER'.
        gs_root-silicon_cathe = 1.
      ENDIF.

      wa_ivrow-ins_date      = <fs_bundle_pdf>-dateinsert.
      wa_ivrow-ins_shift     = <fs_bundle_pdf>-shiftinsert.
      wa_ivrow-ins_daysno    = <fs_bundle_pdf>-nodays.
      wa_ivrow-ins_indcathe  = <fs_bundle_pdf>-cathindicat.
      wa_ivrow-ins_washand   = <fs_bundle_pdf>-hand.
      wa_ivrow-ins_sterile   = <fs_bundle_pdf>-article.
      wa_ivrow-ins_urethral  = <fs_bundle_pdf>-urethral.
      wa_ivrow-ins_catheby   = <fs_bundle_pdf>-catheter.
      wa_ivrow-ins_allowurine = <fs_bundle_pdf>-allowurine.
      APPEND wa_ivrow TO tt_ivrow.
      CLEAR wa_ivrow.

      LOOP AT it_main_pdf ASSIGNING FIELD-SYMBOL(<ls_main_pdf>).
        ls_unique_date-maindate = <ls_main_pdf>-zdate.
        APPEND ls_unique_date TO it_unique_dates.
      ENDLOOP.
      SORT it_unique_dates BY maindate DESCENDING.
      DELETE ADJACENT DUPLICATES FROM it_unique_dates COMPARING maindate.
      LOOP AT it_unique_dates INTO DATA(ls_dates).
        wa_vrow-main_date = ls_dates-maindate.

        LOOP AT it_main_pdf ASSIGNING FIELD-SYMBOL(<fs_main_pdf>) WHERE zdate = ls_dates-maindate.
          SHIFT  <fs_main_pdf>-MDay LEFT DELETING LEADING '0'.
          SHIFT  <fs_main_pdf>-eday LEFT DELETING LEADING '0'.
          SHIFT  <fs_main_pdf>-nday LEFT DELETING LEADING '0'.

          wa_main_shift-main_sub1_shift     = 'M'.
          wa_main_shift-main_sub1_daysno    = <fs_main_pdf>-MDay.
          wa_main_shift-main_sub1_cdrain    = <fs_main_pdf>-MClose.
          wa_main_shift-main_sub1_keep      = <fs_main_pdf>-MKeep.
          wa_main_shift-main_sub1_unobflow  = <fs_main_pdf>-MUnob.
          wa_main_shift-main_sub1_meatal    = <fs_main_pdf>-MMeatal.
          wa_main_shift-main_sub1_securecath = <fs_main_pdf>-MSecure.
          wa_main_shift-main_sub1_review    = <fs_main_pdf>-MReview.
          wa_main_shift-main_sub1_prosecure = <fs_main_pdf>-MAppro.
          wa_main_shift-main_sub1_approprit = <fs_main_pdf>-MProperly.
          wa_main_shift-main_sub1_sign      =  <fs_main_pdf>-MSig.

          wa_main_shift-main_sub2_shift      = 'E'.
          wa_main_shift-main_sub2_daysno     = <fs_main_pdf>-eDay.
          wa_main_shift-main_sub2_cdrain     = <fs_main_pdf>-eClose.
          wa_main_shift-main_sub2_keep       = <fs_main_pdf>-eKeep.
          wa_main_shift-main_sub2_unobflow   = <fs_main_pdf>-eUnob.
          wa_main_shift-main_sub2_meatal     = <fs_main_pdf>-eMeatal.
          wa_main_shift-main_sub2_securecath = <fs_main_pdf>-eSecure.
          wa_main_shift-main_sub2_review     = <fs_main_pdf>-eReview.
          wa_main_shift-main_sub2_prosecure  = <fs_main_pdf>-eAppro.
          wa_main_shift-main_sub2_approprit  = <fs_main_pdf>-eProperly.
          wa_main_shift-main_sub2_sign       = <fs_main_pdf>-eSig.

          wa_main_shift-main_sub3_shift       = 'N'     .
          wa_main_shift-main_sub3_daysno      = <fs_main_pdf>-eDay.
          wa_main_shift-main_sub3_cdrain    = <fs_main_pdf>-eClose.
          wa_main_shift-main_sub3_keep      = <fs_main_pdf>-eKeep.
          wa_main_shift-main_sub3_unobflow  = <fs_main_pdf>-eUnob.
          wa_main_shift-main_sub3_meatal    = <fs_main_pdf>-eMeatal.
          wa_main_shift-main_sub3_securecath = <fs_main_pdf>-eSecure.
          wa_main_shift-main_sub3_review    = <fs_main_pdf>-eReview.
          wa_main_shift-main_sub3_prosecure = <fs_main_pdf>-eAppro.
          wa_main_shift-main_sub3_approprit = <fs_main_pdf>-eProperly.
          wa_main_shift-main_sub2_sign        = <fs_main_pdf>-nSig.

        ENDLOOP.
        APPEND wa_main_shift TO tt_main_shift.
        CLEAR: <fs_main_pdf>.
        wa_vrow-main_shift = tt_main_shift.
        APPEND wa_vrow TO tt_vrow.
        CLEAR : tt_main_shift, wa_vrow.
      ENDLOOP.
      gs_root-ivrow = tt_ivrow.
      gs_root-vrow  = tt_vrow.
      DATA: ls_cookies TYPE if_web_http_request=>cookies .
      DATA: base64encoder TYPE REF TO cl_web_http_utility.
      DATA(demo_mode) = abap_false.

      DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
      DATA tpuser TYPE string.
      DATA tppassword TYPE string.

      http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
                                    ( name = 'x-csrf-token' value = 'fetch' )
                                    ).

      DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

      lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

      CALL TRANSFORMATION ztrans_cauti_bundle SOURCE root = gs_root  RESULT XML lo_xml_conv.
      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination) =
               cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

          "adding headers
          DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
          lo_web_http_request->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code) = http_response->get_status( ).
          DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).


          DATA(cookies) = http_response->get_cookies(  ).
          DATA(http_response_body) =  http_response->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token )
                                ).
          LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
            lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                           i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
          ENDLOOP.
          lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
          DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
          DATA(lv_response) = lo_web_http_response->get_text( ).
          DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      SPLIT lv_response AT ',' INTO TABLE DATA(itab).

      LOOP AT itab INTO DATA(ls_tab).

        IF sy-tabix EQ 1.
          SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len) = strlen( ls_tab ).
          w_len = w_len - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token) = ls_tab+0(w_len).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

        ENDIF.

      ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_CAUTI_BUNDLE' ).

          "create HTTP client by destination
          DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .

          "adding headers
          DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
          lo_web_http_request2->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          TRY.
              DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error.
              "handle exception
          ENDTRY.
          DATA(lv_response2) = lo_web_http_response2->get_text( ).


          DATA lr_data TYPE REF TO data.
          lr_data = /ui2/cl_json=>generate(
            json = lv_response2
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data IS BOUND.
            ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
            __json2abap(
              EXPORTING
                ir_input_data = <data>
              CHANGING
                cr_abap_data = rs_form
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.

      ENDTRY.

      TRY.

          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_CAUTI_BUNDLE/templates/ZYEMR_CAUTI_BUNDLE' ).


          "create HTTP client by destination
          DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .

          "adding headers
          DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
          lo_web_http_request3->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
         lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYEMR_CAUTI_BUNDLE/ZYEMR_CAUTI_BUNDLE"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

          ENDTRY.
          DATA(lv_response3) = lo_web_http_response3->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.


      DATA lr_data2 TYPE REF TO data.
      lr_data2 = /ui2/cl_json=>generate(
    json = lv_response3
    pretty_name = /ui2/cl_json=>pretty_mode-camel_case
  ).
      IF lr_data2 IS BOUND.
        ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
        __json2abap(
            EXPORTING
              ir_input_data = <data2_opd>
            CHANGING
              cr_abap_data = rs_template
        ).
      ENDIF.

**********************************************************************

**********************************************************************
      DATA(ls_output) = lo_xml_conv->get_output(  ).
      DATA: lx_ads TYPE REF TO cx_fp_ads_util.

      TRY.
          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 2 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string =  DATA(lv_trace)
              ev_pdf          =  lv_pdf_output
          ).

        CATCH cx_fp_ads_util INTO lx_ads.
          DATA(lv_err_msg) = lx_ads->get_text( ).
          DATA(lv_err_lmsg) = lx_ads->get_longtext(  ).
          "handle exception
      ENDTRY.
      " =========================================================
      " 6. SAVE PDF TO DATABASE
      " =========================================================
      IF lv_pdf_output IS NOT INITIAL.
        <fs_bundle_pdf>-attachment = lv_pdf_output.
        <fs_bundle_pdf>-mimetype   = 'APPLICATION/PDF'.
        <fs_bundle_pdf>-filename = |{ <fs_bundle_pdf>-patientcode }_CLABSI.PDF|.

        MODIFY ENTITIES OF zycauti_i_bundle IN LOCAL MODE
          ENTITY bundle
          UPDATE FIELDS ( attachment mimetype filename )
          WITH CORRESPONDING #( it_bundle_pdf )
          REPORTED DATA(report_pdf)
          FAILED DATA(failed_pdf).
      ENDIF.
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

  METHOD __get_request.
    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
  ENDMETHOD.

  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        DATA(response_body) = ro_response->get_text( ).
        DATA(response_headers) = ro_response->get_header_fields( ).
      CATCH cx_web_message_error.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).

    ENDTRY.
  ENDMETHOD.

  METHOD setpredefined_data.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sysdate_local)
                                                        TIME DATA(systime_local).

    READ ENTITIES OF zycauti_i_bundle IN LOCAL MODE
    ENTITY bundle ALL FIELDS WITH
   CORRESPONDING #( keys ) RESULT DATA(it_bundle).

    LOOP AT it_bundle ASSIGNING FIELD-SYMBOL(<fs_bundle>).
      IF <fs_bundle>-patientcode IS NOT INITIAL.
        SELECT SINGLE patient_id,
                      full_name,
                      zage,
                      zgender,
                      adm_under
                 FROM zipd_adm WHERE
                 adm_id = @<fs_bundle>-patientcode INTO @DATA(ls_bundle).

        MODIFY ENTITIES OF zycauti_i_bundle IN LOCAL MODE
        ENTITY bundle UPDATE FIELDS ( PatientId patientname age sex consultant zdate ztime )
        WITH VALUE #( ( %key        = <fs_bundle>-%key
                        %is_draft   = <fs_bundle>-%is_draft
                        patientname = ls_bundle-full_name
                        patientid   = ls_bundle-patient_id
                        age         = ls_bundle-zage
                        sex         = ls_bundle-zgender
                        consultant  = ls_bundle-adm_under
                        zdate       = sysdate_local
                        ztime       = systime_local
                        %control    = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           patientid    = if_abap_behv=>mk-on
                           consultant   = if_abap_behv=>mk-on
                           zdate        = if_abap_behv=>mk-on
                           ztime        = if_abap_behv=>mk-on ) ) ) .

      ENDIF.
    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
