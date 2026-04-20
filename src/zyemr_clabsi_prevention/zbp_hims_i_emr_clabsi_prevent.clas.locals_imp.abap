CLASS lhc_zhims_i_emr_clabsi_prevent DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_emr_clabsi_prevent RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_emr_clabsi_prevent RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_emr_clabsi_prevent RESULT result.
    METHODS fetchpatdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_emr_clabsi_prevent~fetchpatdata.
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_emr_clabsi_prevent~print .
**********************************************************************
    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:
      __close_request,
      __conv_path
        IMPORTING
                  iv_path        TYPE string
        RETURNING VALUE(rv_path) TYPE string,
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

**********************************************************************
ENDCLASS.

CLASS lhc_zhims_i_emr_clabsi_prevent IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD fetchpatdata.
    READ ENTITIES OF zhims_i_emr_clabsi_prevent IN LOCAL MODE
    ENTITY zhims_i_emr_clabsi_prevent ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_clabsi).
    DATA(lv_admid) = it_clabsi[ 1 ]-admissionid.
    SELECT SINGLE patient_id FROM zipd_adm
    WHERE adm_id = @lv_admid
    INTO @DATA(lv_patid).

    SELECT SINGLE ztitle, zfname, zmname, zlname, zgender, zage, zage_unit
     FROM zpatient_reg WHERE customerid = @lv_patid
     INTO @DATA(pat_dtel).

    LOOP AT it_clabsi INTO DATA(wa_clabsi).
      SHIFT  pat_dtel-zage LEFT DELETING LEADING '0'.
      CONCATENATE pat_dtel-ztitle pat_dtel-zfname pat_dtel-zmname pat_dtel-zlname INTO wa_clabsi-patient_name SEPARATED BY space.
      CONCATENATE pat_dtel-zage pat_dtel-zage_unit INTO wa_clabsi-age SEPARATED BY space.
      MODIFY ENTITIES OF zhims_i_emr_clabsi_prevent IN LOCAL MODE
      ENTITY zhims_i_emr_clabsi_prevent
      UPDATE FIELDS ( patient_name patient_id age sex )
      WITH VALUE #( (
      %key = wa_clabsi-%key
      %is_draft      = wa_clabsi-%is_draft
      patient_id     = lv_patid
      patient_name   = wa_clabsi-patient_name
      age            = wa_clabsi-age
      sex            = pat_dtel-zgender
      %control = VALUE #(
      patient_id    = if_abap_behv=>mk-on
      patient_name  = if_abap_behv=>mk-on
      age           = if_abap_behv=>mk-on
      sex           = if_abap_behv=>mk-on
       ) ) )
         MAPPED    DATA(mapped_resp)
         FAILED    DATA(failed_resp)
         REPORTED  DATA(reported_resp).
    ENDLOOP.
    CLEAR : wa_clabsi.
  ENDMETHOD.
  METHOD __close_request.

  ENDMETHOD.

  METHOD __conv_path.

  ENDMETHOD.

  METHOD __get_request.
    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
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

  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        DATA(response_body) = ro_response->get_text( ).
        DATA(response_headers) = ro_response->get_header_fields( ).
      CATCH cx_web_message_error.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).

    ENDTRY.
  ENDMETHOD.


  METHOD print.
    TYPES:
      " 1. Line type for MAIN_SHIFT table
      BEGIN OF ty_main_shift,
        main_sub1_shift      TYPE string,
        main_sub1_daysno     TYPE string,
        main_sub1_linesec    TYPE string,
        main_sub1_handhyg    TYPE string,
        main_sub1_scrth      TYPE string,
        main_sub1_prosite    TYPE string,
        main_sub1_transdress TYPE string,
        main_sub1_repdress   TYPE string,
        main_sub1_revcath    TYPE string,
        main_sub1_sign       TYPE string,

        main_sub2_shift      TYPE string,
        main_sub2_daysno     TYPE string,
        main_sub2_linesec    TYPE string,
        main_sub2_handhyg    TYPE string,
        main_sub2_scrth      TYPE string,
        main_sub2_prosite    TYPE string,
        main_sub2_transdress TYPE string,
        main_sub2_repdress   TYPE string,
        main_sub2_revcath    TYPE string,
        main_sub2_sign       TYPE string,

        main_sub3_shift      TYPE string,
        main_sub3_daysno     TYPE string,
        main_sub3_linesec    TYPE string,
        main_sub3_handhyg    TYPE string,
        main_sub3_scrth      TYPE string,
        main_sub3_prosite    TYPE string,
        main_sub3_transdress TYPE string,
        main_sub3_repdress   TYPE string,
        main_sub3_revcath    TYPE string,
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
        ins_date     TYPE string,
        ins_shift    TYPE string,
        ins_daysno   TYPE string,
        ins_surghand TYPE string,
        ins_maxbar   TYPE string,
        ins_chorskin TYPE string,
        ins_prosite  TYPE string,
        ins_prodrep  TYPE string,
        ins_docname  TYPE string,
        ins_insno    TYPE string,
      END OF ty_ivrow,
      tt_ivrow TYPE STANDARD TABLE OF ty_ivrow WITH DEFAULT KEY.


    DATA: tt_ivrow TYPE STANDARD TABLE OF ty_ivrow WITH DEFAULT KEY,
          wa_ivrow TYPE ty_ivrow.

    TYPES:
      " 3. Main ROOT Structure
      BEGIN OF ty_root,
        " Header fields
        pname       TYPE string,
        age         TYPE string,
        sex         TYPE string,
        nconsultant TYPE string,
        zdate       TYPE string,
        ztime       TYPE string,
        uhid_no     TYPE string,
        ivrow       TYPE tt_ivrow,
        vrow        TYPE tt_vrow,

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
    READ ENTITIES OF zhims_i_emr_clabsi_prevent IN LOCAL MODE
      ENTITY zhims_i_emr_clabsi_prevent
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(it_clabsi_pdf).

    READ ENTITIES OF zhims_i_emr_clabsi_prevent IN LOCAL MODE
      ENTITY zhims_i_emr_clabsi_prevent BY \_mainbundle
      ALL FIELDS WITH CORRESPONDING #( it_clabsi_pdf )
      RESULT DATA(it_main_pdf).

    " --- C. MAIN LOOP ---
    LOOP AT it_clabsi_pdf ASSIGNING FIELD-SYMBOL(<fs_clabsi_pdf>).

      IF <fs_clabsi_pdf>-%is_draft NE if_abap_behv=>mk-off.
        CONTINUE.
      ENDIF.
      SHIFT  <fs_clabsi_pdf>-no_days  LEFT DELETING LEADING '0'.
       SHIFT  <fs_clabsi_pdf>-number_attempts LEFT DELETING LEADING '0'.
      SHIFT  <fs_clabsi_pdf>-age LEFT DELETING LEADING '0'.
      gs_root-pname        = <fs_clabsi_pdf>-patient_name  .
      gs_root-age          = <fs_clabsi_pdf>-age  .
      gs_root-sex          = <fs_clabsi_pdf>-sex  .
      gs_root-nconsultant  = <fs_clabsi_pdf>-consultant  .
      gs_root-zdate        = <fs_clabsi_pdf>-zdate  .
      gs_root-ztime        = <fs_clabsi_pdf>-ztime  .
      gs_root-uhid_no      = <fs_clabsi_pdf>-patient_id  .

      wa_ivrow-ins_date       = <fs_clabsi_pdf>-dateinsert       .
      wa_ivrow-ins_shift      = <fs_clabsi_pdf>-shiftinsert      .
      wa_ivrow-ins_daysno     = <fs_clabsi_pdf>-no_days          .
      wa_ivrow-ins_surghand   = <fs_clabsi_pdf>-surg_hand        .
      wa_ivrow-ins_maxbar     = <fs_clabsi_pdf>-maimal_barrier   .
      wa_ivrow-ins_chorskin   = <fs_clabsi_pdf>-chlor_skin       .
      wa_ivrow-ins_prosite    = <fs_clabsi_pdf>-proper_site      .
      wa_ivrow-ins_prodrep    = <fs_clabsi_pdf>-proper_drap      .
      wa_ivrow-ins_docname    = <fs_clabsi_pdf>-docname          .
      wa_ivrow-ins_insno      = <fs_clabsi_pdf>-number_attempts  .
      APPEND wa_ivrow TO tt_ivrow.
      CLEAR wa_ivrow.
      LOOP AT it_main_pdf ASSIGNING FIELD-SYMBOL(<ls_main_pdf>).
        ls_unique_date-maindate = <ls_main_pdf>-maindate.
        APPEND ls_unique_date TO it_unique_dates.
      ENDLOOP.
      SORT it_unique_dates BY maindate DESCENDING.
      DELETE ADJACENT DUPLICATES FROM it_unique_dates COMPARING maindate.
      LOOP AT it_unique_dates INTO DATA(ls_dates).
        wa_vrow-main_date = ls_dates-maindate.

        LOOP AT it_main_pdf ASSIGNING FIELD-SYMBOL(<fs_main_pdf_m>) WHERE maindate = ls_dates-maindate AND mainshift = 'M' .
          SHIFT  <fs_main_pdf_m>-mainno_days LEFT DELETING LEADING '0'.
          wa_main_shift-main_sub1_shift       = <fs_main_pdf_m>-mainshift      .
          wa_main_shift-main_sub1_daysno      = <fs_main_pdf_m>-mainno_days    .
          wa_main_shift-main_sub1_linesec     = <fs_main_pdf_m>-line_dressing  .
          wa_main_shift-main_sub1_handhyg     = <fs_main_pdf_m>-hand_hygine    .
          wa_main_shift-main_sub1_scrth       = <fs_main_pdf_m>-scrab_thehub   .
          wa_main_shift-main_sub1_prosite     = <fs_main_pdf_m>-pro_site       .
          wa_main_shift-main_sub1_transdress  = <fs_main_pdf_m>-trans_dress    .
          wa_main_shift-main_sub1_repdress    = <fs_main_pdf_m>-repla_dress    .
          wa_main_shift-main_sub1_revcath     = <fs_main_pdf_m>-review_cath    .
          wa_main_shift-main_sub1_sign        = <fs_main_pdf_m>-sign_user      .

        ENDLOOP.
        LOOP AT it_main_pdf ASSIGNING FIELD-SYMBOL(<fs_main_pdf_e>) WHERE maindate = ls_dates-maindate AND mainshift = 'E' .
          SHIFT  <fs_main_pdf_e>-mainno_days LEFT DELETING LEADING '0'.
          wa_main_shift-main_sub2_shift       = <fs_main_pdf_e>-mainshift      .
          wa_main_shift-main_sub2_daysno      = <fs_main_pdf_e>-mainno_days    .
          wa_main_shift-main_sub2_linesec     = <fs_main_pdf_e>-line_dressing  .
          wa_main_shift-main_sub2_handhyg     = <fs_main_pdf_e>-hand_hygine    .
          wa_main_shift-main_sub2_scrth       = <fs_main_pdf_e>-scrab_thehub   .
          wa_main_shift-main_sub2_prosite     = <fs_main_pdf_e>-pro_site       .
          wa_main_shift-main_sub2_transdress  = <fs_main_pdf_e>-trans_dress    .
          wa_main_shift-main_sub2_repdress    = <fs_main_pdf_e>-repla_dress    .
          wa_main_shift-main_sub2_revcath     = <fs_main_pdf_e>-review_cath    .
          wa_main_shift-main_sub2_sign        = <fs_main_pdf_e>-sign_user      .

        ENDLOOP.
        LOOP AT it_main_pdf ASSIGNING FIELD-SYMBOL(<fs_main_pdf_n>) WHERE maindate = ls_dates-maindate AND mainshift = 'N' .
          SHIFT  <fs_main_pdf_n>-mainno_days LEFT DELETING LEADING '0'.
          wa_main_shift-main_sub3_shift       = <fs_main_pdf_n>-mainshift      .
          wa_main_shift-main_sub3_daysno      = <fs_main_pdf_n>-mainno_days    .
          wa_main_shift-main_sub3_linesec     = <fs_main_pdf_n>-line_dressing  .
          wa_main_shift-main_sub3_handhyg     = <fs_main_pdf_n>-hand_hygine    .
          wa_main_shift-main_sub3_scrth       = <fs_main_pdf_n>-scrab_thehub   .
          wa_main_shift-main_sub3_prosite     = <fs_main_pdf_n>-pro_site       .
          wa_main_shift-main_sub3_transdress  = <fs_main_pdf_n>-trans_dress    .
          wa_main_shift-main_sub3_repdress    = <fs_main_pdf_n>-repla_dress    .
          wa_main_shift-main_sub3_revcath     = <fs_main_pdf_n>-review_cath    .
          wa_main_shift-main_sub3_sign        = <fs_main_pdf_n>-sign_user      .

        ENDLOOP.
        APPEND wa_main_shift TO tt_main_shift.
        CLEAR: <fs_main_pdf_m>,  <fs_main_pdf_n>,  <fs_main_pdf_e>.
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

      CALL TRANSFORMATION ztrans_emr_clabsi_prevent SOURCE root = gs_root  RESULT XML lo_xml_conv.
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
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_CLABSI_PREVENTION' ).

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
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_CLABSI_PREVENTION/templates/ZYEMR_CLABSI_PREVENTION' ).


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
         lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYEMR_CLABSI_PREVENTION/ZYEMR_CLABSI_PREVENTION"}' ).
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
        <fs_clabsi_pdf>-attachment = lv_pdf_output.
        <fs_clabsi_pdf>-mimetype   = 'APPLICATION/PDF'.
        <fs_clabsi_pdf>-filename = |{ <fs_clabsi_pdf>-admissionid }_CLABSI.PDF|.

        MODIFY ENTITIES OF zhims_i_emr_clabsi_prevent IN LOCAL MODE
          ENTITY zhims_i_emr_clabsi_prevent
          UPDATE FIELDS ( attachment mimetype filename )
          WITH CORRESPONDING #( it_clabsi_pdf )
          REPORTED DATA(report_pdf)
          FAILED DATA(failed_pdf).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
