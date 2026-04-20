CLASS lhc_fluidentry DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS set_current_time FOR DETERMINE ON MODIFY
      IMPORTING keys FOR fluidentry~set_current_time.

ENDCLASS.

CLASS lhc_fluidentry IMPLEMENTATION.

  METHOD set_current_time.


    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).

    READ ENTITIES OF zfluid_i_patient IN LOCAL MODE
    ENTITY fluidentry ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_entries) .

    LOOP AT lt_entries ASSIGNING FIELD-SYMBOL(<ls_entry>) .
      MODIFY ENTITIES OF zfluid_i_patient IN LOCAL MODE
      ENTITY fluidentry
      UPDATE FIELDS ( time )
      WITH VALUE #(  ( %key      = <ls_entry>-%key
                       %is_draft = <ls_entry>-%is_draft
                       time = systime_local
                  %control =  VALUE #( time = if_abap_behv=>mk-on
                   )
                   )
                   ) .

    ENDLOOP.



  ENDMETHOD.

ENDCLASS.

CLASS lhc_patientinfo DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR patientinfo RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR patientinfo RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR patientinfo~setpredefined_data.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR patientinfo RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION patientinfo~print_form  RESULT result.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.
ENDCLASS.

CLASS lhc_patientinfo IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'INT_OUT'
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

  METHOD setpredefined_data.

    READ ENTITIES OF zfluid_i_patient IN LOCAL MODE
    ENTITY patientinfo ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    LOOP AT it_patient INTO DATA(wa_patient).
      SELECT SINGLE * FROM zshift_i_patient_reg WHERE patientid = @wa_patient-patientid INTO @DATA(ls_patient).

      SELECT SINGLE uhid FROM zipd_adm WHERE patient_id = @wa_patient-patientid INTO @DATA(lv_uhid) .

      MODIFY ENTITIES OF zfluid_i_patient IN LOCAL MODE
      ENTITY patientinfo
      UPDATE FIELDS ( name age sex uhid underdr adm_id )
      WITH VALUE #( ( %key = wa_patient-%key
                       %is_draft = wa_patient-%is_draft
                       name            = ls_patient-fullname
                       age             = ls_patient-age
                       sex            = ls_patient-gender
                       uhid           =  lv_uhid
                       underdr         = ls_patient-admunder
                       adm_id          = ls_patient-admid
            %control  = VALUE #(
                        name         = if_abap_behv=>mk-on
                        age          = if_abap_behv=>mk-on
                        sex          = if_abap_behv=>mk-on
                        uhid         = if_abap_behv=>mk-on
                        underdr      = if_abap_behv=>mk-on
                        adm_id       = if_abap_behv=>mk-on
                        ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'INT_OUT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zfluid_i_patient IN LOCAL MODE
    ENTITY patientinfo ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

      LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).

      APPEND VALUE #(
   %tky = <fs_patient>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_patient>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   ) TO result.

    ENDLOOP.


  ENDMETHOD.

  METHOD  print_form .

    TYPES: BEGIN OF st_row1,
             time       TYPE zfluid_entry-time,
             oral_rt    TYPE zfluid_entry-oral_rt,
             blood      TYPE zfluid_entry-blood,
             tpn        TYPE zfluid_entry-tpn,
             medicine   TYPE zfluid_entry-medicine,
             med_amt    TYPE zfluid_entry-medicine_amt,
             iv         TYPE zfluid_entry-iv_fluid,
             iv_amt     TYPE zfluid_entry-iv_fluid_amt,
             tot_intake TYPE zfluid_entry-intake_total,
             urine      TYPE zfluid_entry-urine,
             rtasp      TYPE zfluid_entry-rt_asp,
             stool      TYPE zfluid_entry-stool,
             vomit      TYPE zfluid_entry-vomit,
             drain1     TYPE zfluid_entry-drain1,
             drain2     TYPE zfluid_entry-drain2,
             tot_output TYPE zfluid_entry-output_total,
           END OF st_row1,

           BEGIN OF st_xml,
             pname         TYPE zpatient_date-full_name,
             age           TYPE zage,
             sex           TYPE zgender,
             underdr       TYPE zpat_info_date-adm_under,
             uhid          TYPE zuhid,
             entry_date    TYPE zpat_info_date-entry_date,
             specialnote   TYPE zpatient_date-special_note,
             final_intake  TYPE string,
             final_output  TYPE string,
             final_balance TYPE string,
             nursem        TYPE string,
             nursee        TYPE string,
             nursen        TYPE string,
             row1          TYPE STANDARD TABLE OF st_row1 WITH DEFAULT KEY,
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

    DATA: lt_xml  TYPE STANDARD TABLE OF st_xml,
          wa_xml  TYPE st_xml,
          lt_row1 TYPE STANDARD TABLE OF st_row1,
          wa_row1 TYPE st_row1.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.

    DATA : lv_intake_sum TYPE zde_intake_amt,
           lv_output_sum TYPE zde_intake_amt,
           lv_balance    TYPE zde_intake_amt.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    "Read the data
    READ ENTITIES OF zfluid_i_patient IN LOCAL MODE
    ENTITY patientinfo ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    "loop over patient to get the rows from fluid entries
    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).
      SELECT * FROM zfluid_entry WHERE patientid = @<fs_patient>-patientid
              AND entrydate = @<fs_patient>-entrydate INTO TABLE @DATA(lt_fluid_entry).

      "fill patient info (header)
      wa_xml-pname = <fs_patient>-name.
      wa_xml-age = <fs_patient>-age.
      wa_xml-sex = <fs_patient>-sex.
*      wa_xml-uhid = <fs_patient>-uhid.
      wa_xml-uhid = <fs_patient>-patientid.
      wa_xml-entry_date = <fs_patient>-entrydate.
      wa_xml-underdr = <fs_patient>-underdr.
      wa_xml-specialnote = <fs_patient>-specialnote .
      wa_xml-nursem = <fs_patient>-nursesignm .
      wa_xml-nursee = <fs_patient>-nursesigne .
      wa_xml-nursen = <fs_patient>-nursesignn .

      lv_intake_sum = 0 .
      lv_output_sum = 0 .
      LOOP AT lt_fluid_entry ASSIGNING FIELD-SYMBOL(<fs_fluid_entry>) .
        wa_row1-time   = <fs_fluid_entry>-time .
        wa_row1-oral_rt   = <fs_fluid_entry>-oral_rt .
        wa_row1-blood   = <fs_fluid_entry>-blood.
        wa_row1-tpn   = <fs_fluid_entry>-tpn .
        wa_row1-medicine   = <fs_fluid_entry>-medicine .
        wa_row1-med_amt   = <fs_fluid_entry>-medicine_amt .
        wa_row1-iv   = <fs_fluid_entry>-iv_fluid .
        wa_row1-iv_amt   = <fs_fluid_entry>-iv_fluid_amt .
        wa_row1-tot_intake   = <fs_fluid_entry>-intake_total .
        wa_row1-urine   = <fs_fluid_entry>-urine .
        wa_row1-rtasp   = <fs_fluid_entry>-rt_asp .
        wa_row1-stool   = <fs_fluid_entry>-stool .
        wa_row1-vomit   = <fs_fluid_entry>-vomit .
        wa_row1-drain1   = <fs_fluid_entry>-drain1 .
        wa_row1-drain2   = <fs_fluid_entry>-drain2 .
        wa_row1-tot_output  = <fs_fluid_entry>-output_total .

        APPEND wa_row1 TO lt_row1.

        lv_intake_sum += wa_row1-tot_intake .
        lv_output_sum += wa_row1-tot_output .
      ENDLOOP.

      lv_balance = lv_intake_sum - lv_output_sum .

      wa_xml-final_intake = lv_intake_sum .
      wa_xml-final_output = lv_output_sum .
      wa_xml-final_balance = |{ lv_balance }| .

      CLEAR : lv_intake_sum,lv_output_sum,lv_balance .

      MOVE-CORRESPONDING lt_row1 TO wa_xml-row1.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_intake_output SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZDAILY_INTAKE_OUTPUT' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZDAILY_INTAKE_OUTPUT/templates/ZDAILY_INTAKE_OUTPUT' ).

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
*              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZDAILY_INTAKE_OUTPUT"}' ).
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

      <fs_patient>-attachment = lv_pdf.
      <fs_patient>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Daily Input Outake Chart_' <fs_patient>-patientid '_' <fs_patient>-entrydate  '.PDF' INTO <fs_patient>-filename.

      MODIFY ENTITIES OF zfluid_i_patient IN LOCAL MODE
      ENTITY patientinfo
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_patient )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zfluid_i_patient IN LOCAL MODE
      ENTITY patientinfo
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP. "loop over it_patient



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

ENDCLASS.
