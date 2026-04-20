CLASS lhc_incidentreporting DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR incidentreporting RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR incidentreporting RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR incidentreporting RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR incidentreporting~setpredefined_data.
    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION incidentreporting~print_form RESULT result.
    METHODS description_visibility FOR DETERMINE ON MODIFY
      IMPORTING keys FOR incidentreporting~description_visibility.
    METHODS medintervexp_visibility FOR DETERMINE ON MODIFY
      IMPORTING keys FOR incidentreporting~medintervexp_visibility.
    METHODS othersinc_visibility FOR DETERMINE ON MODIFY
      IMPORTING keys FOR incidentreporting~othersinc_visibility.
    METHODS check_data FOR VALIDATE ON SAVE
      IMPORTING keys FOR incidentreporting~check_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_incidentreporting IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zincident_i_reporting IN LOCAL MODE
    ENTITY incidentreporting ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    LOOP AT it_incidents ASSIGNING FIELD-SYMBOL(<fs_incident>).
      IF <fs_incident>-uhid IS NOT INITIAL.
        SELECT SINGLE patient_id, adm_id, full_name, zage, zgender, uhid, adm_under FROM zipd_adm
          WHERE patient_id = @<fs_incident>-uhid INTO @DATA(ls_incident).

        MODIFY ENTITIES OF zincident_i_reporting IN LOCAL MODE
        ENTITY incidentreporting UPDATE FIELDS ( patientname age sex )
        WITH VALUE #( ( %key = <fs_incident>-%key
                        %is_draft = <fs_incident>-%is_draft
                        patientname = ls_incident-full_name
                        age = ls_incident-zage
                        sex = ls_incident-zgender
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on ) ) ) .

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD print_form.

    TYPES: BEGIN OF st_xml,
             "patientid       TYPE zincident_report-patient_id,
             incidentdate    TYPE zincident_report-incident_date,
             incident        TYPE i,
             sentinelevent   TYPE i,
             time            TYPE zincident_report-time,
             location        TYPE zincident_report-location,
             department      TYPE zincident_report-department,
             staff           TYPE i,
             inpatient       TYPE i,
             outpatient      TYPE i,
             visitors        TYPE i,
             outsourcestaff  TYPE i,
             others_cb       TYPE i,
             patientname     TYPE zincident_report-patient_name,
             uhid            TYPE zincident_report-uhid,
             age             TYPE zincident_report-age,
             sex             TYPE zincident_report-sex,
             staffname       TYPE zincident_report-staff_name,
             staffdesg       TYPE zincident_report-staff_desg,
             staffdep        TYPE zincident_report-staff_dep,
             clinassocinc    TYPE i,
             medinc          TYPE i,
             persaccinj      TYPE i,
             secinc          TYPE i,
             fireinc         TYPE i,
             labinc          TYPE i,
             radinc          TYPE i,
             equiprop        TYPE i,
             violenceabuse   TYPE i,
             othersinc       TYPE i,
             overviewinc     TYPE zincident_report-overview_inc,
             immediateaction TYPE zincident_report-immediate_action,
             mi_yes_cb       TYPE i,
             mi_no_cb        TYPE i,
             mi_na_cb        TYPE i,
             medinterexp     TYPE zincident_report-med_interv_exp,
             reportname      TYPE zincident_report-report_name,
             reportdept      TYPE zincident_report-report_dept,
             involvename     TYPE zincident_report-involve_name,
             involvedep      TYPE zincident_report-involve_dep,
             suprcmnt        TYPE zincident_report-supr_cmnt,
             suprname        TYPE zincident_report-supr_name,
             suprdesig       TYPE zincident_report-supr_desig,
             suprdate        TYPE zincident_report-supr_date,
             suprtime        TYPE zincident_report-supr_time,
             inchargecmnt    TYPE zincident_report-incharge_cmnt,
             inchargename    TYPE zincident_report-incharge_name,
             inchargedesig   TYPE zincident_report-incharge_desig,
             inchargedate    TYPE zincident_report-incharge_date,
             inchargetime    TYPE zincident_report-incharge_time,
             reprecname      TYPE zincident_report-rep_rec_name,
             reprecdate      TYPE zincident_report-rep_rec_date,
             reprectime      TYPE zincident_report-rep_rec_time,
             increpnum       TYPE zincident_report-inc_rep_num,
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


    "Read the data
    READ ENTITIES OF zincident_i_reporting IN LOCAL MODE
    ENTITY incidentreporting ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    "loop over patient to get the rows from fluid entries
    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).

      "  wa_xml-patientid = <fs_patient>-patientid .
      wa_xml-incidentdate = <fs_patient>-incidentdate .
      wa_xml-time = <fs_patient>-time .
      wa_xml-location = <fs_patient>-location.
      wa_xml-department = <fs_patient>-department.
      wa_xml-patientname = <fs_patient>-patientname.
      wa_xml-uhid = <fs_patient>-uhid .
      wa_xml-age = <fs_patient>-age.
      wa_xml-sex = <fs_patient>-sex.
      wa_xml-staffname = <fs_patient>-staffname.
      wa_xml-staffdesg = <fs_patient>-staffdesg.
      wa_xml-staffdep = <fs_patient>-staffdep.
      wa_xml-clinassocinc = COND #( WHEN <fs_patient>-clinassocinc EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-medinc = COND #( WHEN <fs_patient>-medinc EQ 'YES' THEN 1 ELSE 0 ) .
      wa_xml-persaccinj = COND #( WHEN <fs_patient>-persaccinj EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-secinc = COND #( WHEN <fs_patient>-secinc EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-fireinc = COND #( WHEN <fs_patient>-fireinc EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-labinc = COND #( WHEN <fs_patient>-labinc EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-radinc = COND #( WHEN <fs_patient>-radinc EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-equiprop = COND #( WHEN <fs_patient>-equipprop EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-violenceabuse = COND #( WHEN <fs_patient>-violenceabuse EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-othersinc = COND #( WHEN <fs_patient>-othersinc EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-overviewinc = <fs_patient>-overviewinc.
      wa_xml-immediateaction = <fs_patient>-immediateaction.
      wa_xml-mi_yes_cb = COND #( WHEN <fs_patient>-medinterv EQ 'YES' THEN 1 ELSE 0 ) .
      wa_xml-mi_no_cb = COND #( WHEN <fs_patient>-medinterv EQ 'NO' THEN 1 ELSE 0 ) .
      wa_xml-mi_na_cb = COND #( WHEN <fs_patient>-medinterv EQ 'NA' THEN 1 ELSE 0 ) .
      wa_xml-medinterexp = <fs_patient>-medintervexp.
      wa_xml-reportname = <fs_patient>-reportname.
      wa_xml-reportdept = <fs_patient>-reportdept.
      wa_xml-involvename = <fs_patient>-involvename.
      wa_xml-involvedep = <fs_patient>-involvedep.
      wa_xml-suprcmnt = <fs_patient>-suprcmnt.
      wa_xml-suprname = <fs_patient>-suprname.
      wa_xml-suprdesig = <fs_patient>-suprdesig.
      wa_xml-suprdate = <fs_patient>-suprdate.
      wa_xml-suprtime = <fs_patient>-suprtime.
      wa_xml-inchargecmnt = <fs_patient>-inchargecmnt.
      wa_xml-inchargename = <fs_patient>-inchargename.
      wa_xml-inchargedesig = <fs_patient>-inchargedesig.
      wa_xml-inchargedate = <fs_patient>-inchargedate.
      wa_xml-inchargetime = <fs_patient>-inchargetime.
      wa_xml-reprecname = <fs_patient>-reprecname.
      wa_xml-reprecdate = <fs_patient>-reprecdate.
      wa_xml-reprectime = <fs_patient>-reprectime.
      wa_xml-increpnum = <fs_patient>-increpnum.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_incident_report SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZREQUISITION' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZREQUISITION/templates/ZREQUISITION' ).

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

      <fs_patient>-attachment = lv_pdf.
      <fs_patient>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Incident Report_' <fs_patient>-uhid '_' <fs_patient>-incidentdate  '.PDF' INTO <fs_patient>-filename.

      MODIFY ENTITIES OF zincident_i_reporting IN LOCAL MODE
      ENTITY incidentreporting
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_patient )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zincident_i_reporting IN LOCAL MODE
      ENTITY incidentreporting
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).


    ENDLOOP.  "loop over it_patient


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

  METHOD description_visibility.

    DATA: lt_update TYPE TABLE FOR UPDATE zincident_i_reporting.

    READ ENTITIES OF zincident_i_reporting IN LOCAL MODE
  ENTITY incidentreporting ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    lt_update = VALUE #( FOR ls_incidents IN it_incidents (
  %tky = ls_incidents-%tky
  isothers = xsdbool( ls_incidents-personinvolved <> 'OTHERS' )
  %control = VALUE #( isothers = if_abap_behv=>mk-on ) ) ).


    MODIFY ENTITIES OF zincident_i_reporting IN LOCAL MODE
    ENTITY incidentreporting UPDATE FROM lt_update.


  ENDMETHOD.

  METHOD medintervexp_visibility.

    DATA: lt_update TYPE TABLE FOR UPDATE zincident_i_reporting.

    READ ENTITIES OF zincident_i_reporting IN LOCAL MODE
  ENTITY incidentreporting ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    lt_update = VALUE #( FOR ls_incidents IN it_incidents (
  %tky = ls_incidents-%tky
  ismedinterv = xsdbool( ls_incidents-medinterv <> 'YES' )
  %control = VALUE #( ismedinterv = if_abap_behv=>mk-on ) ) ).


    MODIFY ENTITIES OF zincident_i_reporting IN LOCAL MODE
    ENTITY incidentreporting UPDATE FROM lt_update.

  ENDMETHOD.

  METHOD othersinc_visibility.

    DATA: lt_update TYPE TABLE FOR UPDATE zincident_i_reporting.

    READ ENTITIES OF zincident_i_reporting IN LOCAL MODE
  ENTITY incidentreporting ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    lt_update = VALUE #( FOR ls_incidents IN it_incidents (
  %tky = ls_incidents-%tky
  isothersincdescrip = xsdbool( ls_incidents-othersinc <> 'YES' )
  %control = VALUE #( isothersincdescrip = if_abap_behv=>mk-on ) ) ).


    MODIFY ENTITIES OF zincident_i_reporting IN LOCAL MODE
    ENTITY incidentreporting UPDATE FROM lt_update.


  ENDMETHOD.

  METHOD check_data.

    READ ENTITIES OF zincident_i_reporting IN LOCAL MODE
    ENTITY incidentreporting ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    LOOP AT it_incidents ASSIGNING FIELD-SYMBOL(<fs_incidents>).

      IF <fs_incidents>-clinassocinc <> 'YES' AND <fs_incidents>-medinc <> 'YES' AND <fs_incidents>-persaccinj <> 'YES'
        AND <fs_incidents>-secinc <> 'YES' AND <fs_incidents>-fireinc <> 'YES' AND <fs_incidents>-labinc <> 'YES'
            AND <fs_incidents>-radinc <> 'YES' AND <fs_incidents>-equipprop <> 'YES'  AND <fs_incidents>-violenceabuse <> 'YES'
             AND <fs_incidents>-othersinc <> 'YES'.

        APPEND VALUE #( %tky = <fs_incidents>-%tky ) TO failed-incidentreporting.
        APPEND VALUE #( %tky = <fs_incidents>-%tky
                       %msg = new_message_with_text(
    text = 'Select an Incident Type.'
    severity = if_abap_behv_message=>severity-error
  ) ) TO reported-incidentreporting.

      ENDIF.

      IF <fs_incidents>-medinterv = '' OR <fs_incidents>-medinterv = 'NA'.

        APPEND VALUE #( %tky = <fs_incidents>-%tky ) TO failed-incidentreporting.
        APPEND VALUE #( %tky = <fs_incidents>-%tky
                       %msg = new_message_with_text(
    text = 'Specify if any medical intervention was done.'
    severity = if_abap_behv_message=>severity-error
  ) ) TO reported-incidentreporting.

      ENDIF.
    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
