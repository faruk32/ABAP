CLASS lhc_anaesthesiaconsent DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR anaesthesiaconsent RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR anaesthesiaconsent RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR anaesthesiaconsent RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION anaesthesiaconsent~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR anaesthesiaconsent~setpredefined_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_anaesthesiaconsent IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zianaes_cons IN LOCAL MODE
     ENTITY anaesthesiaconsent ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data ASSIGNING FIELD-SYMBOL(<fs_data>).
      IF <fs_data>-admid IS NOT INITIAL.
        SELECT SINGLE full_name, zage, zgender, adm_under,
          adm_date, adm_time FROM zipd_adm WHERE adm_id = @<fs_data>-admid INTO @DATA(ls_data).


        MODIFY ENTITIES OF zianaes_cons IN LOCAL MODE
        ENTITY anaesthesiaconsent UPDATE FIELDS ( patientname age sex consultant )
        WITH VALUE #( ( %key = <fs_data>-%key
                        %is_draft = <fs_data>-%is_draft
                        patientname = ls_data-full_name
                        age = ls_data-zage
                        sex = ls_data-zgender
                        consultant = ls_data-adm_under

                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           consultant = if_abap_behv=>mk-on  ) ) ) .

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD print_form.

    TYPES: BEGIN OF st_xml,
             uhid          TYPE zcanaes_cons-admid,
             pname         TYPE zcanaes_cons-patientname,
             age           TYPE zcanaes_cons-age,
             sex           TYPE zcanaes_cons-sex,
             consultant    TYPE zcanaes_cons-consultant,
             inp           TYPE string,
             inpyes        TYPE i,
             inpno         TYPE i,
             patname       TYPE zcanaes_cons-patientname,
             drname        TYPE zcanaes_cons-admunder,
             drname2       TYPE zcanaes_cons-authdoc,
             gayes         TYPE i,
             gano          TYPE i,
             spinalyes     TYPE i,
             spinalno      TYPE i,
             nbyes         TYPE i,
             nbno          TYPE i,
             ivyes         TYPE i,
             ivno          TYPE i,
             masedyes      TYPE i,
             masedno       TYPE i,
             mawosedyes    TYPE i,
             mawosedno     TYPE i,
             asa1yes       TYPE i,
             asa1no        TYPE i,
             asa2yes       TYPE i,
             asa2no        TYPE i,
             asa3yes       TYPE i,
             asa3no        TYPE i,
             asa4yes       TYPE i,
             asa4no        TYPE i,
             asa5yes       TYPE i,
             asa5no        TYPE i,
             asa6yes       TYPE i,
             asa6no        TYPE i,
             asa1eyes      TYPE i,
             asa1eno       TYPE i,
             asa2eyes      TYPE i,
             asa2eno       TYPE i,
             asa3eyes      TYPE i,
             asa3eno       TYPE i,
             asa4eyes      TYPE i,
             asa4eno       TYPE i,
             asa5eyes      TYPE i,
             asa5eno       TYPE i,
             patspecrisk   TYPE zcanaes_cons-patrisk,
             highriskcause TYPE zcanaes_cons-highrisk,
             posscompl     TYPE zcanaes_cons-possiblecomplications,
             specnote      TYPE zcanaes_cons-procnotes,
             actpoint      TYPE zcanaes_cons-actionpoints,
             identityyes   TYPE i,
             identityno    TYPE i,
             obsyes        TYPE i,
             obsno         TYPE i,
             patname2      TYPE zcanaes_cons-patientname2,
             patsign       TYPE zcanaes_cons-patsign,
             patdt         TYPE string,
             subname       TYPE zcanaes_cons-subdecision,
             subrel        TYPE zcanaes_cons-subrelation,
             subreason     TYPE zcanaes_cons-subreason,
             subsign       TYPE zcanaes_cons-subsign,
             subdt         TYPE string,
             witname       TYPE zcanaes_cons-witnessname,
             witrel        TYPE zcanaes_cons-witnessrelation,
             witsign       TYPE zcanaes_cons-witnesssign,
             witdt         TYPE string,
             intname       TYPE zcanaes_cons-interpretername,
             inttransl     TYPE zcanaes_cons-interpretertranslation,
             intsign       TYPE zcanaes_cons-interpretersign,
             intdt         TYPE string,
             docname       TYPE string,
             docdt         TYPE string,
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

    READ ENTITIES OF zianaes_cons IN LOCAL MODE
     ENTITY anaesthesiaconsent ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data ASSIGNING FIELD-SYMBOL(<fs_data>).

      SELECT SINGLE patient_id FROM zipd_adm WHERE adm_id = @<fs_data>-admid INTO @wa_xml-uhid.

      wa_xml-pname = <fs_data>-patientname.
      wa_xml-age = <fs_data>-age.
      wa_xml-sex = <fs_data>-sex.
      wa_xml-consultant = <fs_data>-consultant.
      wa_xml-inp = <fs_data>-admid.
      wa_xml-inpyes = COND #( WHEN <fs_data>-interservice EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-inpno = COND #( WHEN <fs_data>-interservice NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-patname = <fs_data>-name.
      wa_xml-drname = <fs_data>-admunder.
      wa_xml-drname2     = <fs_data>-authdoc.
      wa_xml-gayes = COND #( WHEN <fs_data>-generalanaethesia EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-gano = COND #( WHEN <fs_data>-generalanaethesia NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-spinalyes = COND #( WHEN <fs_data>-spinal EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-spinalno = COND #( WHEN <fs_data>-spinal NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-nbyes = COND #( WHEN <fs_data>-nerveblock EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-nbno = COND #( WHEN <fs_data>-nerveblock NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-ivyes = COND #( WHEN <fs_data>-intravenous EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-ivno = COND #( WHEN <fs_data>-intravenous NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-masedyes = COND #( WHEN <fs_data>-withsedation EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-masedno = COND #( WHEN <fs_data>-withsedation NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-mawosedyes = COND #( WHEN <fs_data>-withoutsedation EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-mawosedno = COND #( WHEN <fs_data>-withoutsedation NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa1yes = COND #( WHEN <fs_data>-asa1 EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa1no  = COND #( WHEN <fs_data>-asa1 NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa2yes = COND #( WHEN <fs_data>-asa2 EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa2no  = COND #( WHEN <fs_data>-asa2 NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa3yes = COND #( WHEN <fs_data>-asa3 EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa3no  = COND #( WHEN <fs_data>-asa3 NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa4yes = COND #( WHEN <fs_data>-asa4 EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa4no  = COND #( WHEN <fs_data>-asa4 NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa5yes = COND #( WHEN <fs_data>-asa5 EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa5no  = COND #( WHEN <fs_data>-asa5 NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa6yes = COND #( WHEN <fs_data>-asa6 EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa6no  = COND #( WHEN <fs_data>-asa6 NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa1eyes = COND #( WHEN <fs_data>-asa1e EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa1eno  = COND #( WHEN <fs_data>-asa1e NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa2eyes = COND #( WHEN <fs_data>-asa2e EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa2eno  = COND #( WHEN <fs_data>-asa2e NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa3eyes = COND #( WHEN <fs_data>-asa3e EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa3eno  = COND #( WHEN <fs_data>-asa3e NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa4eyes = COND #( WHEN <fs_data>-asa4e EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa4eno  = COND #( WHEN <fs_data>-asa4e NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-asa5eyes = COND #( WHEN <fs_data>-asa5e EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-asa5eno  = COND #( WHEN <fs_data>-asa5e NE 'YES'  THEN 1 ELSE 0 ).

      wa_xml-patspecrisk = <fs_data>-patrisk.
      wa_xml-highriskcause = <fs_data>-highrisk.
      wa_xml-posscompl = <fs_data>-possiblecomplications.
      wa_xml-specnote = <fs_data>-procnotes.
      wa_xml-actpoint = <fs_data>-actionpoints.
      wa_xml-identityyes = COND #( WHEN <fs_data>-identitynotrevealed EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-identityno = COND #( WHEN <fs_data>-identitynotrevealed NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-obsyes = COND #( WHEN <fs_data>-observers EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-obsno = COND #( WHEN <fs_data>-observers NE 'YES' THEN 1 ELSE 0 ).
      wa_xml-patname2 = <fs_data>-patientname2.
      wa_xml-patsign = <fs_data>-patsign.
      wa_xml-patdt = |{ <fs_data>-patdate DATE = USER } { <fs_data>-pattime TIME = USER }|.
      wa_xml-subname = <fs_data>-subdecision.
      wa_xml-subrel = <fs_data>-subrelation.
      wa_xml-subreason = <fs_data>-subreason.
      wa_xml-subsign = <fs_data>-subsign.
      wa_xml-subdt = |{ <fs_data>-subdate DATE = USER }  { <fs_data>-subtime TIME = USER }|.
      wa_xml-witname = <fs_data>-witnessdecision.
      wa_xml-witrel = <fs_data>-witnessrelation.
      wa_xml-witsign = <fs_data>-witnesssign.
      wa_xml-witdt = | { <fs_data>-witnessdate DATE = USER } { <fs_data>-witnesstime TIME = USER } |.
      wa_xml-intname = <fs_data>-interpreterdecision.
      wa_xml-inttransl = <fs_data>-interpretertranslation.
      wa_xml-intsign = <fs_data>-interpretersign.
      wa_xml-intdt = |{ <fs_data>-interpreterdate } { <fs_data>-interpretertime }|.
      wa_xml-docname = | { <fs_data>-docname } { <fs_data>-docsign } { <fs_data>-docreg }|.
      wa_xml-docdt = |{ <fs_data>-docdate DATE = USER } { <fs_data>-doctime TIME = USER }|.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zanaes_consent SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZANAESTHESIA_CONTENT' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZANAESTHESIA_CONTENT/templates/ZANAESTHESIA_CONTENT' ).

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
'{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZANAESTHESIA_CONTENT/ZANAESTHESIA_CONTENT"}' ).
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

      <fs_data>-attachment = lv_pdf.
      <fs_data>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'AnaesthesiaConsent_' <fs_data>-admid '_' <fs_data>-patientname  '.PDF' INTO <fs_data>-filename.

      MODIFY ENTITIES OF zianaes_cons IN LOCAL MODE
      ENTITY anaesthesiaconsent
      UPDATE FIELDS ( attachment filename mimetype  )
           WITH CORRESPONDING #( it_data )
           REPORTED DATA(report_pdf)
           FAILED DATA(failed_pdf).


      READ ENTITIES OF zianaes_cons IN LOCAL MODE
      ENTITY anaesthesiaconsent
      ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(dis) .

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
