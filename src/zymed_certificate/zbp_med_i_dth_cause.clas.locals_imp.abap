CLASS lhc_certdeathcause DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR certdeathcause RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR certdeathcause RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR certdeathcause RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION certdeathcause~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR certdeathcause~setpredefined_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_certdeathcause IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD print_form.

    TYPES: BEGIN OF st_xml,
             admid                   TYPE zmed_i_dth_cause-admid,
             bednum                  TYPE zmed_i_dth_cause-bednum,
             expirydate              TYPE zmed_i_dth_cause-expirydate,
             expirytime              TYPE zmed_i_dth_cause-expirytims,
             deceasedname            TYPE zmed_i_dth_cause-deceasedname,
             sexmale                 TYPE c LENGTH 1,
             sexfemale               TYPE c LENGTH 1,
             sexothers               TYPE c LENGTH 1,
             ageyear                 TYPE c LENGTH 1,
             agemonth                TYPE c LENGTH 1,
             ageday                  TYPE c LENGTH 1,
             agehour                 TYPE c LENGTH 1,
             immediatecause          TYPE zmed_i_dth_cause-immediatecause,
             immediatecauseicd       TYPE zmed_i_dth_cause-immediatecauseicd,
             antecedentcause         TYPE zmed_i_dth_cause-antecedentcause,
             antecedentcauseicd      TYPE zmed_i_dth_cause-antecedentcauseicd,
             significantcondition    TYPE zmed_i_dth_cause-significantcondition,
             significantconditionicd TYPE zmed_i_dth_cause-significantconditionicd,
             statisticalofficeruse   TYPE zmed_i_dth_cause-statisticalofficeruse,
             natural                 TYPE c LENGTH 1,
             accident                TYPE c LENGTH 1,
             suicide                 TYPE c LENGTH 1,
             homicide                TYPE c LENGTH 1,
             pendinginvestigation    TYPE c LENGTH 1,
             injuryoccur             TYPE zmed_i_dth_cause-injuryoccur,
             femalepregnant          TYPE c LENGTH 1,
             dateofverification      TYPE zmed_i_dth_cause-dateofverification,
             dateofverification2     TYPE zmed_i_dth_cause-dateofverification,
             signmedicalofficer1     TYPE zmed_i_dth_cause-signaturemo,
             name1                   TYPE zmed_i_dth_cause-nameblockletter,
             regnum1                 TYPE zmed_i_dth_cause-registrationnum,
             admid2                  TYPE zmed_i_dth_cause-admid,
             patientname             TYPE zmed_i_dth_cause-patientname,
             patientrelname          TYPE zmed_i_dth_cause-patientrelname,
             religion                TYPE zmed_i_dth_cause-religion,
             age                     TYPE zmed_i_dth_cause-age,
             sex                     TYPE zmed_i_dth_cause-sex,
             bednum2                 TYPE zmed_i_dth_cause-bednum,
             entrydate               TYPE zmed_i_dth_cause-expirydate,
             entrytime               TYPE zmed_i_dth_cause-expirytims,
             expirydate2             TYPE zmed_i_dth_cause-expirydate,
             expirytime2             TYPE zmed_i_dth_cause-expirytims,
             deathcause              TYPE zmed_i_dth_cause-deathcause,
             entrydate2              TYPE zmed_i_dth_cause-expirydate,
             signmedicalofficer2     TYPE zmed_i_dth_cause-signaturemo,
             name2                   TYPE zmed_i_dth_cause-nameblockletter,
             regnum2                 TYPE zmed_i_dth_cause-registrationnum,
             slno                    TYPE zde_char20,
             Address                 TYPE zde_char200,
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
          http_header_fields TYPE if_web_http_request=>name_value_pairs,
          lv_count           TYPE zde_char10,
          text_nm            TYPE zde_char20.

    READ ENTITIES OF zmed_i_dth_cause IN LOCAL MODE
     ENTITY certdeathcause ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_deaths).

    LOOP AT it_deaths ASSIGNING FIELD-SYMBOL(<fs_death>).

      SELECT COUNT( * ) FROM zmed_cert INTO @DATA(lv_count1).
      lv_count = 152.
      lv_count = lv_count + lv_count1.
      SHIFT lv_count LEFT DELETING LEADING space.
      CONCATENATE 'DHHI/DC/' lv_count INTO text_nm.

      wa_xml-slno = text_nm.
      wa_xml-admid = <fs_death>-admid.
      wa_xml-admid2 = <fs_death>-admid.
      wa_xml-bednum = <fs_death>-bednum.
      wa_xml-deceasedname = <fs_death>-deceasedname.
      wa_xml-expirydate = <fs_death>-expirydate.
      wa_xml-expirytime = <fs_death>-expirytims.
      CASE <fs_death>-sex.
        WHEN 'MALE'.
          wa_xml-sexmale = 1.
        WHEN 'FEMALE'.
          wa_xml-sexfemale = 1.
        WHEN OTHERS.
          wa_xml-sexothers = 1.
      ENDCASE.

      CASE <fs_death>-agedeath.
        WHEN 'In Days'.
          wa_xml-ageday = 1.
        WHEN 'In Months'.
          wa_xml-agemonth = 1.
        WHEN 'In Years'.
          wa_xml-ageyear = 1.
        WHEN 'In Hours'.
          wa_xml-agehour = 1.
      ENDCASE.
      wa_xml-immediatecause = <fs_death>-immediatecause.
      wa_xml-immediatecauseicd = <fs_death>-immediatecauseicd.
      wa_xml-antecedentcause = <fs_death>-antecedentcause.
      wa_xml-antecedentcauseicd = <fs_death>-antecedentcauseicd.
      wa_xml-significantcondition = <fs_death>-significantcondition.
      wa_xml-significantconditionicd = <fs_death>-significantconditionicd.
      wa_xml-statisticalofficeruse = <fs_death>-statisticalofficeruse.

      CASE <fs_death>-mannerofdeath.
        WHEN 'NATURAL'.
          wa_xml-natural = 1.
        WHEN 'ACCIDENT'.
          wa_xml-accident = 1.
        WHEN 'SUICIDE'.
          wa_xml-suicide = 1.
        WHEN 'HOMICIDE'.
          wa_xml-homicide = 1.
        WHEN OTHERS.
          wa_xml-pendinginvestigation = 1.
      ENDCASE.

      wa_xml-injuryoccur = <fs_death>-injuryoccur.

      IF <fs_death>-femalepregnanat = 'YES'.
        wa_xml-femalepregnant = 1.
      ENDIF.
      wa_xml-dateofverification = <fs_death>-dateofverification.
      wa_xml-dateofverification2 = <fs_death>-dateofverification.
      wa_xml-signmedicalofficer1 = <fs_death>-signaturemo.
      wa_xml-name1 = <fs_death>-nameblockletter.
      wa_xml-regnum1 = <fs_death>-registrationnum.
      wa_xml-patientname = <fs_death>-patientname.
      wa_xml-patientrelname = <fs_death>-patientrelname.
      wa_xml-religion = <fs_death>-religion.
      wa_xml-age = <fs_death>-age.
      wa_xml-sex = <fs_death>-sex.
      wa_xml-bednum2 = <fs_death>-bednum.
      wa_xml-entrydate = <fs_death>-admdate.
      wa_xml-entrytime = <fs_death>-admtime.
      wa_xml-expirydate2 = <fs_death>-expirydate.
      wa_xml-expirytime2 = <fs_death>-expirytims.
      wa_xml-deathcause = <fs_death>-deathcause.
      wa_xml-entrydate2 = <fs_death>-entrydate2.
      wa_xml-signmedicalofficer2 = <fs_death>-signaturemo2.
      wa_xml-name2 = <fs_death>-nameblockletter2.
      wa_xml-regnum2 = <fs_death>-registrationnum2.
      wa_xml-Address = <fs_death>-address.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zmed_c_dth_cause SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMEDCERT_DEATH_CAUSE' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMEDCERT_DEATH_CAUSE/templates/ZMEDCERT_DEATH_CAUSE' ).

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
'{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZMEDCERT_DEATH_CAUSE/ZMEDCERT_DEATH_CAUSE"}' ).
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

      <fs_death>-attachment = lv_pdf.
      <fs_death>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Med_Cert_Death_' <fs_death>-admid '_' <fs_death>-patientname  '.PDF' INTO <fs_death>-filename.

      MODIFY ENTITIES OF zmed_i_dth_cause IN LOCAL MODE
      ENTITY certdeathcause
      UPDATE FIELDS ( attachment filename mimetype  )
           WITH CORRESPONDING #( it_deaths )
           REPORTED DATA(report_pdf)
           FAILED DATA(failed_pdf).


      READ ENTITIES OF zmed_i_dth_cause IN LOCAL MODE
      ENTITY certdeathcause
      ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(dis) .

      result = VALUE #( FOR diss IN dis
             ( %tky   = diss-%tky
               %param = diss ) ).



    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zmed_i_dth_cause IN LOCAL MODE
     ENTITY certdeathcause ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_deaths).

    LOOP AT it_deaths ASSIGNING FIELD-SYMBOL(<fs_death>).
      IF <fs_death>-admid IS NOT INITIAL.
        SELECT SINGLE
        full_name, zage, zgender, rel, adm_date, adm_time, alloc_bed
        FROM zipd_adm
        WHERE adm_id = @<fs_death>-admid
        INTO @DATA(ls_death) .

        MODIFY ENTITIES OF zmed_i_dth_cause IN LOCAL MODE
        ENTITY certdeathcause UPDATE FIELDS ( patientname  age sex bednum admdate admtime )
        WITH VALUE #( ( %key = <fs_death>-%key
                        %is_draft = <fs_death>-%is_draft
                        patientname = ls_death-full_name
                        bednum = ls_death-alloc_bed
                        age = ls_death-zage
                        sex = ls_death-zgender
                        admdate = ls_death-adm_date
                        admtime = ls_death-adm_time
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           admdate = if_abap_behv=>mk-on
                           admtime = if_abap_behv=>mk-on
                           bednum = if_abap_behv=>mk-on
                            ) ) ) .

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

ENDCLASS.
