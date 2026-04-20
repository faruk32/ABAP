CLASS lhc_radiologyrequest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR radiologyrequest RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR radiologyrequest RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR radiologyrequest RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION radiologyrequest~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR radiologyrequest~setpredefined_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_radiologyrequest IMPLEMENTATION.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'RAD_REQ'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zradio_i_req IN LOCAL MODE
     ENTITY radiologyrequest ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_requests).

    LOOP AT it_requests ASSIGNING FIELD-SYMBOL(<fs_request>).

      APPEND VALUE #(
   %tky = <fs_request>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_request>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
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
    WHERE appname = 'RAD_REQ'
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
             pname                  TYPE zradio_req-patient_name,
             age                    TYPE zradio_req-age,
             sex                    TYPE zradio_req-sex,
             uhid                   TYPE zipd_adm-patient_id,
             inpno                  TYPE zradio_req-adm_id,
             consultant             TYPE zradio_req-consultant,
             doa                    TYPE zradio_req-doa,
             mdate                  TYPE zradio_req-entry_date,
             mtime                  TYPE zradio_req-entry_time,
             ref_consultant         TYPE zradio_req-ref_consultant,
             film_to                TYPE zradio_req-report,
             appointment            TYPE zradio_req-appointment,
             preg_yes_cb            TYPE i,
             preg_no_cb             TYPE i,
             lmp                    TYPE zradio_req-lmp,
             mammography_cb         TYPE i,
             mammography            TYPE zradio_req-mammo_descrip,
             xray_cb                TYPE i,
             xray                   TYPE zradio_req-xray_descrip,
             usg_cb                 TYPE i,
             usg                    TYPE zradio_req-usg_descrip,
             ctscan_cb              TYPE i,
             ctscan                 TYPE zradio_req-ctscan_descrip,
             mri_cb                 TYPE i,
             mri                    TYPE zradio_req-mri_descrip,
             otherscan_cb           TYPE i,
             otherscan              TYPE zradio_req-others_descrip,
             radiation_dose         TYPE zradio_req-rad_dose,
             sec                    TYPE zradio_req-sec,
             allergies_cb           TYPE i,
             infection_cb           TYPE i,
             correct_patient_cb     TYPE i,
             correct_patient_desc   TYPE zradio_req-corr_pat_descrip,
             correct_side_cb        TYPE i,
             correct_side_desc      TYPE zradio_req-corr_side_descrip,
             correct_procedure_cb   TYPE i,
             correct_procedure_desc TYPE zradio_req-corr_proc_descrip,
             clinical_question      TYPE zradio_req-clinic_indic,
             other_exam             TYPE zradio_req-other_exam,
             clinical_sign          TYPE zradio_req-refer_sign,
             sign_date              TYPE zradio_req-refer_date,
             authorised_by          TYPE zradio_req-authorized,
             authorise_date         TYPE zradio_req-auth_date,
             operator               TYPE zradio_req-operator,
             operator_date          TYPE zradio_req-oper_date,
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

    READ ENTITIES OF zradio_i_req IN LOCAL MODE
    ENTITY radiologyrequest ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_requests) .


    LOOP AT it_requests ASSIGNING FIELD-SYMBOL(<fs_request>).

      wa_xml-pname = <fs_request>-patientname .
      wa_xml-age = <fs_request>-age .
      wa_xml-sex = <fs_request>-sex .
      wa_xml-uhid = <fs_request>-Uhid .
      wa_xml-inpno = <fs_request>-admid .
      wa_xml-consultant = <fs_request>-consultant .
      wa_xml-doa = <fs_request>-doa .
      wa_xml-mdate = <fs_request>-entrydate .
      wa_xml-mtime = <fs_request>-entrytime .
      wa_xml-ref_consultant = <fs_request>-refconsultant .
      wa_xml-film_to = <fs_request>-report .
      wa_xml-appointment = <fs_request>-appointment .
      wa_xml-preg_yes_cb = COND #( WHEN <fs_request>-pregnant EQ 'YES' THEN 1 ) .
      wa_xml-preg_no_cb = COND #( WHEN <fs_request>-pregnant EQ 'NO' THEN 1 ) .
      wa_xml-lmp = <fs_request>-lmp .
      wa_xml-mammography_cb = COND #( WHEN <fs_request>-mammography EQ 'YES' THEN 1 ) .
      wa_xml-mammography = <fs_request>-mammodescrip .
      wa_xml-xray_cb = COND #( WHEN <fs_request>-xray EQ 'YES' THEN 1 ) .
      wa_xml-xray = <fs_request>-xraydescrip .
      wa_xml-usg_cb = COND #( WHEN <fs_request>-usg  EQ 'YES' THEN 1 ) .
      wa_xml-usg = <fs_request>-usgdescrip .
      wa_xml-ctscan_cb = COND #( WHEN <fs_request>-ctscan EQ 'YES' THEN 1 ) .
      wa_xml-ctscan = <fs_request>-ctscandescrip .
      wa_xml-mri_cb = COND #( WHEN <fs_request>-mri EQ 'YES' THEN 1 ) .
      wa_xml-mri = <fs_request>-mridescrip .
      wa_xml-otherscan_cb = COND #( WHEN <fs_request>-others EQ 'YES' THEN 1 ) .
      wa_xml-otherscan = <fs_request>-othersdescrip .
      wa_xml-radiation_dose = <fs_request>-raddose .
      wa_xml-sec = <fs_request>-sec .
      wa_xml-allergies_cb = COND #( WHEN <fs_request>-specinstruc EQ 'ALLERGY' THEN 1 ) .
      wa_xml-infection_cb = COND #( WHEN <fs_request>-specinstruc EQ 'INFECTION' THEN 1 ) .
      wa_xml-correct_patient_cb = COND #( WHEN <fs_request>-corrpat EQ 'YES' THEN 1 ) .
      wa_xml-correct_patient_desc = <fs_request>-corrpatdescrip .
      wa_xml-correct_side_cb = COND #( WHEN <fs_request>-corrside EQ 'YES' THEN 1 ) .
      wa_xml-correct_side_desc = <fs_request>-corrsidedescrip .
      wa_xml-correct_procedure_cb = COND #( WHEN <fs_request>-corrproc EQ 'YES' THEN 1 ) .
      wa_xml-correct_procedure_desc = <fs_request>-corrprocdescrip .
      wa_xml-clinical_question = <fs_request>-clinicindic .
      wa_xml-other_exam = <fs_request>-otherexam .
      wa_xml-clinical_sign = <fs_request>-refersign .
      wa_xml-sign_date = <fs_request>-referdate .
      wa_xml-authorised_by = <fs_request>-authorized .
      wa_xml-authorise_date = <fs_request>-authdate .
      wa_xml-operator = <fs_request>-operator .
      wa_xml-operator_date = <fs_request>-operdate .


 "     CLEAR lv_uhid .

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_radiology_request SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZRADIOLOGY_REQUEST' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZRADIOLOGY_REQUEST/templates/ZRADIOLOGY_REQUEST' ).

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
                '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZRADIOLOGY_REQUEST/ZRADIOLOGY_REQUEST"}' ).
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

      <fs_request>-attachment = lv_pdf.
      <fs_request>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Radiology Request_' <fs_request>-admid '_' <fs_request>-patientname  '.PDF' INTO <fs_request>-filename.

      MODIFY ENTITIES OF zradio_i_req IN LOCAL MODE
      ENTITY radiologyrequest
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_requests )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zradio_i_req IN LOCAL MODE
      ENTITY radiologyrequest
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP.




  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zradio_i_req IN LOCAL MODE
     ENTITY radiologyrequest ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_requests).

    LOOP AT it_requests ASSIGNING FIELD-SYMBOL(<fs_request>).
      IF <fs_request>-admid IS NOT INITIAL.
        SELECT SINGLE full_name, zage, zgender, adm_under,
          adm_date,patient_id FROM zipd_adm WHERE adm_id = @<fs_request>-admid INTO @DATA(ls_request).


        MODIFY ENTITIES OF zradio_i_req IN LOCAL MODE
        ENTITY radiologyrequest UPDATE FIELDS ( patientname age sex consultant doa Uhid )
        WITH VALUE #( ( %key = <fs_request>-%key
                        %is_draft = <fs_request>-%is_draft
                        patientname = ls_request-full_name
                        age = ls_request-zage
                        sex = ls_request-zgender
                        consultant = ls_request-adm_under
                        doa = ls_request-adm_date
                        uhid = ls_request-patient_id
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           consultant = if_abap_behv=>mk-on
                           doa  = if_abap_behv=>mk-on
                           uhid = if_abap_behv=>mk-on
                           ) ) ) .

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
