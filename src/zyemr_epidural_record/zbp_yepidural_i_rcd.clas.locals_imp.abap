CLASS lhc_rcd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR rcd RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR rcd RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR rcd RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR rcd~setpredefined_data.
    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION rcd~print_form RESULT result.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_rcd IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zyepidural_i_rcd IN LOCAL MODE
         ENTITY rcd ALL FIELDS WITH
        CORRESPONDING #( keys ) RESULT DATA(it_rcd).

    LOOP AT it_rcd ASSIGNING FIELD-SYMBOL(<fs_rcd>).
      IF <fs_rcd>-admid IS NOT INITIAL.
        SELECT SINGLE patient_id, full_name, zage, zgender, adm_under FROM zipd_adm WHERE adm_id = @<fs_rcd>-admid INTO @DATA(ls_rcd).


        MODIFY ENTITIES OF zyepidural_i_rcd IN LOCAL MODE
        ENTITY rcd UPDATE FIELDS ( PatientId patientname age sex consultant )
        WITH VALUE #( ( %key = <fs_rcd>-%key
                        %is_draft = <fs_rcd>-%is_draft
                        patientname = ls_rcd-full_name
                        patientid = ls_rcd-patient_id
                        age = ls_rcd-zage
                        sex = ls_rcd-zgender
                        consultant = ls_rcd-adm_under
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           patientid = if_abap_behv=>mk-on
                           consultant = if_abap_behv=>mk-on ) ) ) .

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD print_form.

    TYPES: BEGIN OF st_row1,
             cell1 TYPE ztime,
             cell2 TYPE zde_char20,
             cell3 TYPE zde_char20,
             cell4 TYPE zde_char20,
             cell5 TYPE zde_char20,
             cell6 TYPE zde_char20,
             cell7 TYPE zde_char20,
             cell8 TYPE zde_char20,
           END OF st_row1,

           BEGIN OF st_xml,
             pname               TYPE zpatient_name,
             age                 TYPE zage,
             sex                 TYPE zgender,
             consultant          TYPE zint_dcotor,
             Datetime            TYPE utclong,
             uhid                TYPE zpatient_id,
             diagnosis           TYPE zde_char100,
             PROCEDURENAME        TYPE zde_char100,
             date2               TYPE zdate,
             time2               TYPE ztime,
             proceduredoneby     TYPE zde_char50,
             cse                 TYPE zde_cse,
             position            TYPE zde_char50,
             space               TYPE zde_char50,
             technique           TYPE zde_char50,
             depth               TYPE zde_char50,
             catheter            TYPE zde_char50,
             details             TYPE zde_char200,
             paresthesia         TYPE zde_yesno,
             solution            TYPE zde_char200,
             otherissues         TYPE zde_char200,
             apgar               TYPE zde_char50,
             deliverytime        TYPE ztime,
             patientsatisfaction TYPE zde_char200,
             catheterinspection  TYPE zde_char200,
             doctorsign          TYPE zde_char50,
             doctorname          TYPE zde_char50,
             doctordt            TYPE utclong,
             row1                TYPE STANDARD TABLE OF st_row1 WITH DEFAULT KEY,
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

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    READ ENTITIES OF zyepidural_i_rcd IN LOCAL MODE
    ENTITY rcd ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_rcd).

    "loop over patient to get the rows from epidural orders
    LOOP AT it_rcd ASSIGNING FIELD-SYMBOL(<fs_rcd>).
      SELECT * FROM zyepidural_table WHERE adm_id = @<fs_rcd>-admid
                                 AND   zuuid = @<fs_rcd>-zuuid
                                 INTO TABLE @DATA(lt_table).


      "fill patient info (header)
      wa_xml-pname              = <fs_rcd>-PatientName.
      wa_xml-age                = <fs_rcd>-age.
      wa_xml-sex                = <fs_rcd>-sex.
      wa_xml-consultant         = <fs_rcd>-consultant.

      CONVERT DATE <fs_rcd>-zdate
      TIME <fs_rcd>-ztime
      INTO UTCLONG wa_xml-Datetime
      TIME ZONE 'UTC'.

      wa_xml-uhid               = <fs_rcd>-PatientId.
      wa_xml-diagnosis          = <fs_rcd>-dia.
      wa_xml-PROCEDURENAME       = <fs_rcd>-Prcnm.
      wa_xml-date2              = <fs_rcd>-date1.
      wa_xml-time2              = <fs_rcd>-time1.
      wa_xml-proceduredoneby    = <fs_rcd>-prcdby.
      wa_xml-cse                = <fs_rcd>-cse.
      wa_xml-position           = <fs_rcd>-Pos.
      wa_xml-space              = <fs_rcd>-spa.
      wa_xml-technique          = <fs_rcd>-tech.
      wa_xml-depth              = <fs_rcd>-depth.
      wa_xml-catheter           = <fs_rcd>-skin.
      wa_xml-details            = <fs_rcd>-attempt.
      wa_xml-paresthesia        = <fs_rcd>-detail1.
      wa_xml-solution           = <fs_rcd>-solution.
      wa_xml-otherissues        = <fs_rcd>-anyoth1.
      wa_xml-apgar              = <fs_rcd>-apgr.
      wa_xml-deliverytime       = <fs_rcd>-time2.
      wa_xml-patientsatisfaction = <fs_rcd>-PatSat.
      wa_xml-catheterinspection = <fs_rcd>-CathRemBy.
      wa_xml-doctorsign         = <fs_rcd>-docsig.
      wa_xml-doctorname         = <fs_rcd>-docnm.

      CONVERT DATE <fs_rcd>-docdt
      TIME <fs_rcd>-doctm
      INTO UTCLONG wa_xml-doctordt
      TIME ZONE 'UTC'.

      LOOP AT lt_table ASSIGNING FIELD-SYMBOL(<fs_table>).
        wa_row1-cell1 = <fs_table>-ztime.
        wa_row1-cell2 = <fs_table>-infusion.
        wa_row1-cell3 = <fs_table>-bolus.
        wa_row1-cell4 = <fs_table>-level_lr.
        wa_row1-cell5 = <fs_table>-bp.
        wa_row1-cell6 = <fs_table>-puls.
        wa_row1-cell7 = <fs_table>-fhr.
        wa_row1-cell8 = <fs_table>-comm .

        APPEND wa_row1 TO lt_row1.
        CLEAR wa_row1.
      ENDLOOP.

      MOVE-CORRESPONDING lt_row1 TO wa_xml-row1.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zepidurial_record SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEPIDURAL' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEPIDURAL/templates/ZYEPIDURAL' ).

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

      <fs_rcd>-attachment = lv_pdf.
      <fs_rcd>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Epidural Record' <fs_rcd>-admid '_' <fs_rcd>-zdate  '.PDF' INTO <fs_rcd>-filename.

      MODIFY ENTITIES OF zyepidural_i_rcd IN LOCAL MODE
      ENTITY rcd
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_rcd )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zyepidural_i_rcd IN LOCAL MODE
      ENTITY rcd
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


ENDCLASS.
